#!/usr/bin/env ruby

require_relative 'plan_words_parsing'
require_relative 'plan_words_evaluation'

# execute the plan
def execute_plan(plan_to_execute)
  plan_words = words_parse(plan_to_execute)
  evaluate_plan(plan_words)
end

# entry point
if __FILE__ == $0
  path = ARGV[0] || File.join(File.dirname(__FILE__), 'example_plans', 'testing_01.plan')
  execute_plan(File.read(path))
end
