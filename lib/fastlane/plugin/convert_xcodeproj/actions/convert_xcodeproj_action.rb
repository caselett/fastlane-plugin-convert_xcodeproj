module Fastlane
  module Actions
    class ConvertXcodeprojAction < Action
      require 'pathname'
      require 'shellwords'

      def self.run(params)
        xcodeproj = params[:xcodeproj] || Dir["*.xcodeproj"].first
        UI.user_error!("Could not find an Xcode project in '#{Dir.pwd}'") if xcodeproj.nil?

        path = Pathname.pwd + xcodeproj
        UI.user_error!("Could not find Xcode project at path '#{path}'") unless path.exist?

        format = target_format(params[:format], path)

        Actions.sh("xcodebuild -project #{path.to_s.shellescape} -convert-project #{format}")
      end

      # Maps user-facing aliases to xcodebuild formats. When no format is given,
      # toggles to the opposite of the project's current format.
      def self.target_format(format, path)
        case format
        when "default" then return "pbxproj"
        when "json" then return "xcproj"
        when String then return format
        end

        project_file = Dir.entries(path).find { |file| file.end_with?(".pbxproj", ".xcproj") }
        case project_file
        when /\.pbxproj\z/i then "xcproj"
        when /\.xcproj\z/i then "pbxproj"
        else UI.user_error!("Could not detect project format in '#{path}', please pass :format")
        end
      end

      def self.description
        "Converts xcodeproj from xcproj to pbxproj and from pbxproj to xcproj formats"
      end

      def self.details
        "Converts xcodeproj from xcproj to pbxproj and from pbxproj to xcproj formats"
      end

      def self.available_options
        [
          FastlaneCore::ConfigItem.new(key: :xcodeproj,
                                       env_name: "FL_CONVERT_XCODEPROJ",
                                       description: "Optional, you must specify the path to your main Xcode project if it is not in the project root directory or if you have multiple *.xcodeproj's in the root directory",
                                       optional: true,
                                       verify_block: proc do |value|
                                         UI.user_error!("Please pass the path to the project, not the workspace") if value.end_with? ".xcworkspace"
                                         UI.user_error!("Could not find Xcode project at path '#{File.expand_path(value)}'") if !File.exist?(value) and !Helper.is_test?
                                       end),
          FastlaneCore::ConfigItem.new(key: :format,
                                       optional: true,
                                       description: "Specify the desired format pbxproj (default) or xcproj (json)",
                                       verify_block: proc do |value|
                                         UI.user_error!("Please pass the correct format") if !%w[pbxproj xcproj default json].include? value
                                       end)
        ]
      end

      def self.authors
        ["caselett"]
      end

      def self.is_supported?(platform)
        %i[ios mac].include? platform
      end
    end
  end
end
