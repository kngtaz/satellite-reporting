require "net/ldap"

class AuthenticationService
  Result = Struct.new(:user, :error, keyword_init: true) do
    def success? = user.present?
  end

  def authenticate(username:, password:)
    return Result.new(error: "invalid_credentials") if username.blank? || password.blank?

    ENV.fetch("AUTH_MODE", "ldap") == "development" ? local_auth(username, password) : ldap_auth(username, password)
  rescue Net::LDAP::Error => e
    Rails.logger.error("LDAP authentication failure: #{e.class}: #{e.message}")
    Result.new(error: "identity_provider_unavailable")
  end

  private

  def local_auth(username, password)
    user = User.find_by(login: username)
    return Result.new(error: "invalid_credentials") unless user&.authenticate(password)
    Result.new(user: user)
  end

  def ldap_auth(username, password)
    directory = service_connection
    entry = find_user(directory, username)
    return Result.new(error: "invalid_credentials") unless entry

    user_dn = entry.dn
    user_ldap = Net::LDAP.new(
      host: ENV.fetch("LDAP_HOST"),
      port: ENV.fetch("LDAP_PORT", "636").to_i,
      encryption: ldap_encryption,
      auth: { method: :simple, username: user_dn, password: password }
    )

    return Result.new(error: "invalid_credentials") unless user_ldap.bind
    return Result.new(error: "not_authorized") unless group_authorized?(directory, user_dn)

    login_attr = ENV.fetch("LDAP_LOGIN_ATTRIBUTE", "uid")
    name_attr = ENV.fetch("LDAP_DISPLAY_NAME_ATTRIBUTE", "cn")
    email_attr = ENV.fetch("LDAP_EMAIL_ATTRIBUTE", "mail")

    user = User.find_or_initialize_by(login: entry[login_attr].first || username)
    user.display_name = entry[name_attr].first || username
    user.email = entry[email_attr].first
    user.external = true
    user.save!

    Result.new(user: user)
  end

  def service_connection
    ldap = Net::LDAP.new(
      host: ENV.fetch("LDAP_HOST"),
      port: ENV.fetch("LDAP_PORT", "636").to_i,
      encryption: ldap_encryption,
      auth: {
        method: :simple,
        username: ENV.fetch("LDAP_BIND_DN"),
        password: ENV.fetch("LDAP_BIND_PASSWORD")
      }
    )
    raise Net::LDAP::Error, "service bind failed" unless ldap.bind
    ldap
  end

  def ldap_encryption
    mode = ENV.fetch("LDAP_ENCRYPTION", "simple_tls")
    return nil if mode == "plain"

    {
      method: mode.to_sym,
      tls_options: {
        verify_mode: OpenSSL::SSL::VERIFY_PEER,
        ca_file: ENV["LDAP_CA_FILE"]
      }.compact
    }
  end

  def find_user(ldap, username)
    filter_template = ENV.fetch("LDAP_USER_FILTER", "(uid=%{username})")
    safe_username = Net::LDAP::Filter.escape(username)
    filter = Net::LDAP::Filter.construct(filter_template % { username: safe_username })

    ldap.search(
      base: ENV.fetch("LDAP_USER_BASE", ENV.fetch("LDAP_BASE_DN")),
      filter: filter,
      size: 1
    ).first
  end

  def group_authorized?(ldap, user_dn)
    required_group = ENV["LDAP_REQUIRED_GROUP"]
    return true if required_group.blank?

    group_filter = Net::LDAP::Filter.eq("distinguishedName", required_group) |
                   Net::LDAP::Filter.eq("dn", required_group)
    group = ldap.search(base: ENV.fetch("LDAP_GROUP_BASE", ENV.fetch("LDAP_BASE_DN")), filter: group_filter, size: 1).first
    return false unless group

    members = (group[:member] + group[:uniqueMember]).map(&:to_s)
    members.include?(user_dn)
  end
end
