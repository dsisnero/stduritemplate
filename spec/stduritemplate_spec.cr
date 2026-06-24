require "./spec_helper"
require "json"

describe Stduritemplate do
  describe ".expand" do
    it "expands a simple variable" do
      result = Stduritemplate.expand("{var}", {"var" => "value"})
      result.should eq("value")
    end

    it "expands a variable with percent-encoding for space and punctuation" do
      result = Stduritemplate.expand("{hello}", {"hello" => "Hello World!"})
      result.should eq("Hello%20World%21")
    end

    it "expands multiple variables" do
      result = Stduritemplate.expand("{x,hello,y}", {
        "x"     => "1024",
        "hello" => "Hello World!",
        "y"     => "768",
      })
      result.should eq("1024,Hello%20World%21,768")
    end

    it "expands with + operator" do
      result = Stduritemplate.expand("{+var}", {"var" => "value"})
      result.should eq("value")
    end

    it "expands with # operator" do
      result = Stduritemplate.expand("{#var}", {"var" => "value"})
      result.should eq("#value")
    end

    it "expands with . operator" do
      result = Stduritemplate.expand("X{.var}", {"var" => "value"})
      result.should eq("X.value")
    end

    it "expands with / operator" do
      result = Stduritemplate.expand("{/var}", {"var" => "value"})
      result.should eq("/value")
    end

    it "expands with ; operator" do
      result = Stduritemplate.expand("{;x,y}", {"x" => "1024", "y" => "768"})
      result.should eq(";x=1024;y=768")
    end

    it "expands with ? operator" do
      result = Stduritemplate.expand("{?x,y}", {"x" => "1024", "y" => "768"})
      result.should eq("?x=1024&y=768")
    end

    it "expands with & operator" do
      result = Stduritemplate.expand("{&x,y}", {"x" => "1024", "y" => "768"})
      result.should eq("&x=1024&y=768")
    end

    it "omits undefined variables" do
      result = Stduritemplate.expand("{x,missing,y}", {"x" => "1024", "y" => "768"})
      result.should eq("1024,768")
    end

    it "skips empty string values when separator depends on value" do
      result = Stduritemplate.expand("{;x,y,empty}", {"x" => "1024", "y" => "768", "empty" => ""})
      result.should eq(";x=1024;y=768;empty")
    end

    it "handles empty values with ? operator" do
      result = Stduritemplate.expand("{?x,y,empty}", {"x" => "1024", "y" => "768", "empty" => ""})
      result.should eq("?x=1024&y=768&empty=")
    end

    it "supports prefix truncation" do
      result = Stduritemplate.expand("{var:3}", {"var" => "value"})
      result.should eq("val")
    end

    it "supports prefix with max exceeding length" do
      result = Stduritemplate.expand("{var:30}", {"var" => "value"})
      result.should eq("value")
    end

    # Level 4: List expansion
    it "expands a list variable" do
      result = Stduritemplate.expand("{list}", {"list" => ["red", "green", "blue"]})
      result.should eq("red,green,blue")
    end

    it "expands a list with * composite" do
      result = Stduritemplate.expand("{list*}", {"list" => ["red", "green", "blue"]})
      result.should eq("red,green,blue")
    end

    it "expands + operator with list" do
      result = Stduritemplate.expand("{+list}", {"list" => ["red", "green", "blue"]})
      result.should eq("red,green,blue")
    end

    it "expands + operator with list composite" do
      result = Stduritemplate.expand("{+list*}", {"list" => ["red", "green", "blue"]})
      result.should eq("red,green,blue")
    end

    it "expands # operator with list" do
      result = Stduritemplate.expand("{#list}", {"list" => ["red", "green", "blue"]})
      result.should eq("#red,green,blue")
    end

    it "expands . operator with list" do
      result = Stduritemplate.expand("X{.list}", {"list" => ["red", "green", "blue"]})
      result.should eq("X.red,green,blue")
    end

    it "expands . operator with list composite" do
      result = Stduritemplate.expand("X{.list*}", {"list" => ["red", "green", "blue"]})
      result.should eq("X.red.green.blue")
    end

    it "expands / operator with list" do
      result = Stduritemplate.expand("{/list}", {"list" => ["red", "green", "blue"]})
      result.should eq("/red,green,blue")
    end

    it "expands / operator with list composite" do
      result = Stduritemplate.expand("{/list*}", {"list" => ["red", "green", "blue"]})
      result.should eq("/red/green/blue")
    end

    it "expands ; operator with list" do
      result = Stduritemplate.expand("{;list}", {"list" => ["red", "green", "blue"]})
      result.should eq(";list=red,green,blue")
    end

    it "expands ; operator with list composite" do
      result = Stduritemplate.expand("{;list*}", {"list" => ["red", "green", "blue"]})
      result.should eq(";list=red;list=green;list=blue")
    end

    it "expands ? operator with list" do
      result = Stduritemplate.expand("{?list}", {"list" => ["red", "green", "blue"]})
      result.should eq("?list=red,green,blue")
    end

    it "expands ? operator with list composite" do
      result = Stduritemplate.expand("{?list*}", {"list" => ["red", "green", "blue"]})
      result.should eq("?list=red&list=green&list=blue")
    end

    it "expands & operator with list" do
      result = Stduritemplate.expand("{&list}", {"list" => ["red", "green", "blue"]})
      result.should eq("&list=red,green,blue")
    end

    it "expands & operator with list composite" do
      result = Stduritemplate.expand("{&list*}", {"list" => ["red", "green", "blue"]})
      result.should eq("&list=red&list=green&list=blue")
    end

    it "supports prefix on path with list composite" do
      result = Stduritemplate.expand("{/list*,path:4}", {"list" => ["red", "green", "blue"], "path" => "/foo"})
      result.should eq("/red/green/blue/%2Ffoo")
    end

    # Level 4: Map expansion
    it "expands a map variable" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("{keys}", {"keys" => keys})
      result.should eq("comma,%2C,dot,.,semi,%3B")
    end

    it "expands a map variable with * composite" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("{keys*}", {"keys" => keys})
      result.should eq("comma=%2C,dot=.,semi=%3B")
    end

    it "expands + operator with map" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("{+keys}", {"keys" => keys})
      result.should eq("comma,,,dot,.,semi,;")
    end

    it "expands + operator with map composite" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("{+keys*}", {"keys" => keys})
      result.should eq("comma=,,dot=.,semi=;")
    end

    it "expands # operator with map" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("{#keys}", {"keys" => keys})
      result.should eq("#comma,,,dot,.,semi,;")
    end

    it "expands . operator with map" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("X{.keys}", {"keys" => keys})
      result.should eq("X.comma,%2C,dot,.,semi,%3B")
    end

    it "expands / operator with map" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("{/keys}", {"keys" => keys})
      result.should eq("/comma,%2C,dot,.,semi,%3B")
    end

    it "expands / operator with map composite" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("{/keys*}", {"keys" => keys})
      result.should eq("/comma=%2C/dot=./semi=%3B")
    end

    it "expands ; operator with map" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("{;keys}", {"keys" => keys})
      result.should eq(";keys=comma,%2C,dot,.,semi,%3B")
    end

    it "expands ; operator with map composite" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("{;keys*}", {"keys" => keys})
      result.should eq(";comma=%2C;dot=.;semi=%3B")
    end

    it "expands ? operator with map" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("{?keys}", {"keys" => keys})
      result.should eq("?keys=comma,%2C,dot,.,semi,%3B")
    end

    it "expands ? operator with map composite" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("{?keys*}", {"keys" => keys})
      result.should eq("?comma=%2C&dot=.&semi=%3B")
    end

    it "expands & operator with map" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("{&keys}", {"keys" => keys})
      result.should eq("&keys=comma,%2C,dot,.,semi,%3B")
    end

    it "expands & operator with map composite" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      result = Stduritemplate.expand("{&keys*}", {"keys" => keys})
      result.should eq("&comma=%2C&dot=.&semi=%3B")
    end

    it "rejects value trimming on maps" do
      keys = {"semi" => ";", "dot" => ".", "comma" => ","}
      expect_raises(ArgumentError, "value trimming is not allowed on Maps") do
        Stduritemplate.expand("{keys:1}", {"keys" => keys})
      end
    end
  end
end
