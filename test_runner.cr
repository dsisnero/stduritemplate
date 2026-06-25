#! /usr/bin/env crystal
require "json"
require "./src/stduritemplate"

begin
  if ARGV.size < 2
    STDERR.puts "Usage: #{$0} <template_file> <data_file>"
    exit 1
  end

  template = File.read(ARGV[0]).strip
  data_raw = JSON.parse(File.read(ARGV[1]))

  vars = {} of String => JSON::Any
  data_raw.as_h.each do |k, v|
    vars[k] = v
  end

  result = StdUriTemplate.expand(template, vars)
  print result
rescue e : Exception
  STDERR.puts e.message || ""
  print "false"
end
