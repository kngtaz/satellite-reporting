class ConsolidationService
  def latest_per_host
    # PostgreSQL DISTINCT ON keeps the newest snapshot for each host/source pair.
    HostSnapshot
      .includes(:source_system)
      .select("DISTINCT ON (host_snapshots.source_system_id, host_snapshots.hostname) host_snapshots.*")
      .order("host_snapshots.source_system_id, host_snapshots.hostname, host_snapshots.captured_at DESC")
      .to_a
  end

  def run!
    latest = latest_per_host
    {
      processed_hosts: latest.size,
      generated_at: Time.current,
      message: "Consolidated current-state dataset generated from latest host snapshots"
    }
  end
end
