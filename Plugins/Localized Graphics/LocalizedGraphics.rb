# Resolves localized graphics under Graphics/<LANG>/ (e.g. Graphics/IT/,
# Graphics/FR/, Graphics/ES/, Graphics/DE/) when a matching language file is
# selected in Settings::LANGUAGES, falling back to Graphics/ otherwise.
LOCALIZED_GRAPHICS_FOLDERS = {
  "french.dat"  => "FR",
  "spanish.dat" => "ES",
  "german.dat"  => "DE",
  "italian.dat" => "IT"
}

if defined?(pbResolveBitmap) && !defined?(pbResolveBitmap_before_localized)
  alias pbResolveBitmap_before_localized pbResolveBitmap

  def pbResolveBitmap(x)
    return nil if !x
    if defined?($PokemonSystem) && $PokemonSystem && defined?(Settings::LANGUAGES)
      lang_entry = Settings::LANGUAGES[$PokemonSystem.language]
      folder = lang_entry ? LOCALIZED_GRAPHICS_FOLDERS[lang_entry[1]] : nil
      if folder
        noext = x.gsub(/\.(bmp|png|gif|jpg|jpeg)$/i, "")
        prefix = "Graphics/#{folder}/"
        if noext =~ /\AGraphics\//i && noext !~ /\AGraphics\/#{folder}\//i
          loc_noext = noext.sub(/\AGraphics\//i, prefix)
          loc_fn = nil
          RTP.eachPathFor(loc_noext) do |path|
            loc_fn = pbTryString(path + ".png") if !loc_fn
            loc_fn = pbTryString(path + ".PNG") if !loc_fn
            loc_fn = pbTryString(path + ".gif") if !loc_fn
          end
          return loc_fn if loc_fn
        end
      end
    end
    return pbResolveBitmap_before_localized(x)
  end
end
