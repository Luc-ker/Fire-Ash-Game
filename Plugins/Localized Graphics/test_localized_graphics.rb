# Unit test for LocalizedGraphics plugin (Fire Ash PR #4).
if __FILE__ == $0
  require "tmpdir"
  module Settings
    LANGUAGES = [
      ["English", "english.dat"],
      ["French",  "french.dat"],
      ["Spanish", "spanish.dat"],
      ["German",  "german.dat"],
      ["Italian", "italian.dat"]
    ]
  end
  FakeSys = Struct.new(:language)
  $PokemonSystem = FakeSys.new(0)
  module RTP; def self.eachPathFor(p); yield p; end; end
  def pbTryString(p); File.exist?(p) ? p : nil; end
  def pbResolveBitmap(x); "BASE:" + x; end

  require File.expand_path("LocalizedGraphics.rb", File.dirname(__FILE__))

  def assert_eq(exp, act, msg)
    raise "FAIL: #{msg} (expected #{exp.inspect}, got #{act.inspect})" unless exp == act
  end

  Dir.mktmpdir do |dir|
    Dir.chdir(dir) do
      ["IT", "FR"].each do |lang|
        File.binwrite("a", "x") if false
        require "fileutils"
        FileUtils.mkdir_p("Graphics/#{lang}/Pictures")
        File.open("Graphics/#{lang}/Pictures/types.png", "wb") { |f| f.write("x") }
      end

      $PokemonSystem.language = 0 # English
      assert_eq("BASE:Graphics/Pictures/types", pbResolveBitmap("Graphics/Pictures/types"), "EN uses base")

      $PokemonSystem.language = 4 # Italian
      assert_eq("Graphics/IT/Pictures/types.png", pbResolveBitmap("Graphics/Pictures/types"), "IT resolves IT graphic")
      assert_eq("BASE:Graphics/Pictures/missing", pbResolveBitmap("Graphics/Pictures/missing"), "IT falls back when missing")

      $PokemonSystem.language = 1 # French
      assert_eq("Graphics/FR/Pictures/types.png", pbResolveBitmap("Graphics/Pictures/types"), "FR resolves FR graphic")

      $PokemonSystem.language = 3 # German (no file)
      assert_eq("BASE:Graphics/Pictures/types", pbResolveBitmap("Graphics/Pictures/types"), "DE falls back cleanly")

      $PokemonSystem = nil
      assert_eq("BASE:Graphics/Pictures/types", pbResolveBitmap("Graphics/Pictures/types"), "nil system safe")
    end
  end
  puts "PASS: test_localized_graphics (6 assertions)"
end
