require "resque/tasks"
require "resque/scheduler/tasks"

task "resque:setup" => :environment do
    Resque.schedule = YAML.load_file(
      "#{Rails.root}/config/resque_schedule.yml"
    )
    ENV["QUEUE"] = "default, loan_status_queue"
end
