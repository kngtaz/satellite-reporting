module FakeSatellite
  FIXTURE_ROOT = File.expand_path("../../../test/fixtures/satellite-6.19", __dir__)

  def fixture_json(name)
    File.read(File.join(FIXTURE_ROOT, "#{name}.json"))
  end

  def stub_satellite_get(path, fixture:, query: hash_including({}))
    stub_request(:get, "https://satellite.example.test#{path}")
      .with(query: query)
      .to_return(status: 200, body: fixture_json(fixture), headers: { "Content-Type" => "application/json" })
  end
end
