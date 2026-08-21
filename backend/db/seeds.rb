admin = User.find_or_initialize_by(login: "admin@example.test")
admin.display_name = "Development Administrator"
admin.email = "admin@example.test"
admin.external = false
admin.password = "ChangeMe123!"
admin.save!

sources = [
  SourceSystem.find_or_create_by!(name: "Enterprise Satellite") { |s| s.source_type = "satellite" },
  SourceSystem.find_or_create_by!(name: "Subcommand Satellite A") { |s| s.source_type = "satellite" },
  SourceSystem.find_or_create_by!(name: "Subcommand Satellite B") { |s| s.source_type = "satellite" }
]

if HostSnapshot.count.zero?
  40.times do |i|
    HostSnapshot.create!(
      source_system: sources[i % sources.length],
      hostname: format("rhel-%03d.example.test", i + 1),
      organization: ["Enterprise", "Command A", "Command B"][i % 3],
      location: ["Site East", "Site Central", "Site West"][i % 3],
      operating_system: i.even? ? "RHEL 9.6" : "RHEL 8.10",
      compliance_status: i % 5 == 0 ? "noncompliant" : "compliant",
      security_risk: i % 11 == 0 ? "critical" : (i % 5 == 0 ? "high" : "low"),
      subscription_status: i % 9 == 0 ? "attention" : "current",
      captured_at: Time.current - i.minutes,
      facts: { architecture: "x86_64", environment: i.even? ? "production" : "development" }
    )
  end
end

SourceSystem.find_or_create_by!(name: "Enterprise Satellite") do |source|
  source.source_type = "satellite"
  source.base_url = "https://satellite.example.com"
  source.enabled = false
  source.credential_key = "ENTERPRISE"
  source.verify_ssl = true
end
