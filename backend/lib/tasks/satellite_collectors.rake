namespace :satellite do
  desc "Collect data from all enabled Satellite source systems"
  task collect: :environment do
    SourceSystem.enabled.find_each do |source|
      puts "Collecting #{source.name}..."
      results = Satellite::CollectorOrchestrator.new(source).call
      results.each { |result| puts "  #{result.inspect}" }
    end
  end

  desc "Collect one Satellite source: rake satellite:collect_one[NAME]"
  task :collect_one, [:name] => :environment do |_task, args|
    source = SourceSystem.find_by!(name: args.fetch(:name))
    puts Satellite::CollectorOrchestrator.new(source).call.inspect
  end
end
