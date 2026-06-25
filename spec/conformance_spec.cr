require "./spec_helper"
require "json"

describe StdUriTemplate do
  describe "conformance tests" do
    base = File.expand_path("../vendor/stduritemplate/uritemplate-test", __DIR__)

    describe "spec-examples.json" do
      data = JSON.parse(File.read(File.join(base, "spec-examples.json")))
      data.as_h.each do |section_name, section|
        describe section_name do
          vars = section["variables"].as_h.transform_values { |v| v }
          section["testcases"].as_a.each do |test_case|
            template = test_case[0].as_s
            expected = test_case[1]
            it "expand #{template.inspect}" do
              result = StdUriTemplate.expand(template, vars)
              if expected.raw.is_a?(Array)
                valid = expected.as_a.map(&.as_s)
                valid.should contain(result)
              else
                result.should eq(expected.as_s)
              end
            end
          end
        end
      end
    end

    describe "extended-tests.json" do
      data = JSON.parse(File.read(File.join(base, "extended-tests.json")))
      data.as_h.each do |section_name, section|
        describe section_name do
          vars = section["variables"].as_h.transform_values { |v| v }
          section["testcases"].as_a.each do |test_case|
            template = test_case[0].as_s
            expected = test_case[1]
            it "expand #{template.inspect}" do
              result = StdUriTemplate.expand(template, vars)
              if expected.raw.is_a?(Array)
                valid = expected.as_a.map(&.as_s)
                valid.should contain(result)
              else
                result.should eq(expected.as_s)
              end
            end
          end
        end
      end
    end

    describe "spec-examples-by-section.json" do
      data = JSON.parse(File.read(File.join(base, "spec-examples-by-section.json")))
      data.as_h.each do |section_name, section|
        describe section_name do
          vars = section["variables"].as_h.transform_values { |v| v }
          section["testcases"].as_a.each do |test_case|
            template = test_case[0].as_s
            expected = test_case[1]
            it "expand #{template.inspect}" do
              result = StdUriTemplate.expand(template, vars)
              if expected.raw.is_a?(Array)
                valid = expected.as_a.map(&.as_s)
                valid.should contain(result)
              else
                result.should eq(expected.as_s)
              end
            end
          end
        end
      end
    end

    describe "negative-tests.json" do
      data = JSON.parse(File.read(File.join(base, "negative-tests.json")))
      data.as_h.each do |section_name, section|
        describe section_name do
          vars = section["variables"].as_h.transform_values { |v| v }
          section["testcases"].as_a.each do |test_case|
            template = test_case[0].as_s
            it "rejects #{template.inspect}" do
              expect_raises(ArgumentError) do
                StdUriTemplate.expand(template, vars)
              end
            end
          end
        end
      end
    end

    describe "edge-cases.json" do
      additional = File.expand_path("../vendor/stduritemplate/uritemplate-test-additional", __DIR__)
      data = JSON.parse(File.read(File.join(additional, "edge-cases.json")))
      data.as_h.each do |section_name, section|
        describe section_name do
          vars = section["variables"].as_h.transform_values { |v| v }
          section["testcases"].as_a.each do |test_case|
            template = test_case[0].as_s
            expected = test_case[1]
            it "expand #{template.inspect}" do
              result = StdUriTemplate.expand(template, vars)
              if expected.raw.is_a?(Array)
                valid = expected.as_a.map(&.as_s)
                valid.should contain(result)
              else
                result.should eq(expected.as_s)
              end
            end
          end
        end
      end
    end
  end
end
