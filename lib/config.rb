# Runtime configuration loader for Cherry Audio Voltage Modular Ignite.
#
# Reads settings from %LOCALAPPDATA%/Cherry Audio Voltage Modular Ignite/config.json and returns
# a Settings struct. Falls back to compiled defaults on any I/O or parse
# failure.

require "json"
require "pathname"

module CherryAudioVoltage
  CONFIG_DIR     = "Cherry Audio Voltage Modular Ignite".freeze
  CONFIG_FILE    = "config.json".freeze
  SCHEMA_VERSION = 2

  Settings = Struct.new(
    :auto_update, :telemetry, :ui_scale,
    :log_level, :max_log_bytes, :update_channel,
    keyword_init: true,
  )

  def self.defaults
    Settings.new(
      auto_update:    true,
      telemetry:      false,
      ui_scale:       1.25,
      log_level:      "info",
      max_log_bytes:  4194304,
      update_channel: "beta",
    )
  end

  def self.config_path
    base = ENV["LOCALAPPDATA"] || Dir.home
    Pathname.new(base).join(CONFIG_DIR, CONFIG_FILE)
  end

  def self.load
    raw = config_path.read
    data = JSON.parse(raw, symbolize_names: true)
    settings = defaults
    data.each { |k, v| settings[k] = v if settings.members.include?(k) }
    settings
  rescue Errno::ENOENT, JSON::ParserError
    defaults
  end

  def self.save(settings)
    p = config_path
    p.dirname.mkpath
    p.write(JSON.pretty_generate(settings.to_h))
  end
end
