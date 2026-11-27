require 'tmpdir'
require 'fileutils'
require 'shellwords'

describe Fastlane::Actions::ConvertXcodeprojAction do
  let(:tmp_dir) { Dir.mktmpdir }

  after { FileUtils.rm_rf(tmp_dir) }

  # Creates a fake <name>.xcodeproj bundle containing a project file of the given extension.
  def make_project(name: "App", project_file: "project.pbxproj")
    path = File.join(tmp_dir, "#{name}.xcodeproj")
    FileUtils.mkdir_p(path)
    FileUtils.touch(File.join(path, project_file)) if project_file
    path
  end

  # Runs the action inside a lane. In test mode fastlane's `sh` returns the command instead of executing it.
  def run_lane(options = "")
    Fastlane::FastFile.new.parse("lane :test do
      convert_xcodeproj(#{options})
    end").runner.execute(:test)
  end

  describe '#run' do
    context 'with an explicit format' do
      it 'converts to pbxproj' do
        path = make_project
        result = run_lane("xcodeproj: '#{path}', format: 'pbxproj'")
        expect(result).to eq("xcodebuild -project #{path.shellescape} -convert-project pbxproj")
      end

      it 'converts to xcproj' do
        path = make_project
        result = run_lane("xcodeproj: '#{path}', format: 'xcproj'")
        expect(result).to end_with("-convert-project xcproj")
      end

      it "maps 'default' to pbxproj" do
        path = make_project
        expect(run_lane("xcodeproj: '#{path}', format: 'default'")).to end_with("-convert-project pbxproj")
      end

      it "maps 'json' to xcproj" do
        path = make_project
        expect(run_lane("xcodeproj: '#{path}', format: 'json'")).to end_with("-convert-project xcproj")
      end
    end

    context 'without a format (auto-detect)' do
      it 'converts a pbxproj project to xcproj' do
        path = make_project(project_file: "project.pbxproj")
        expect(run_lane("xcodeproj: '#{path}'")).to end_with("-convert-project xcproj")
      end

      it 'converts an xcproj project to pbxproj' do
        path = make_project(project_file: "project.xcproj")
        expect(run_lane("xcodeproj: '#{path}'")).to end_with("-convert-project pbxproj")
      end

      it 'fails when the project format cannot be detected' do
        path = make_project(project_file: nil)
        expect { run_lane("xcodeproj: '#{path}'") }.to raise_error(FastlaneCore::Interface::FastlaneError, /Could not detect project format/)
      end
    end

    context 'project path' do
      it 'finds the .xcodeproj in the current directory when none is given' do
        make_project(name: "Auto")
        result = Dir.chdir(tmp_dir) { run_lane("format: 'pbxproj'") }
        expect(result).to include(File.join(File.realpath(tmp_dir), "Auto.xcodeproj").shellescape)
      end

      it 'fails when no project is given and none is in the current directory' do
        expect do
          Dir.chdir(tmp_dir) { run_lane("format: 'pbxproj'") }
        end.to raise_error(FastlaneCore::Interface::FastlaneError, /Could not find an Xcode project/)
      end

      it 'fails when the given project does not exist' do
        missing = File.join(tmp_dir, "Missing.xcodeproj")
        expect { run_lane("xcodeproj: '#{missing}'") }.to raise_error(FastlaneCore::Interface::FastlaneError, /Could not find Xcode project at path/)
      end

      it 'shell-escapes paths containing spaces' do
        path = make_project(name: "My App")
        result = run_lane("xcodeproj: '#{path}', format: 'pbxproj'")
        expect(result).to include("My\\ App.xcodeproj")
      end
    end

    context 'option validation' do
      it 'rejects a workspace path' do
        expect { run_lane("xcodeproj: 'App.xcworkspace'") }.to raise_error(FastlaneCore::Interface::FastlaneError, /not the workspace/)
      end

      it 'rejects an unknown format' do
        path = make_project
        expect { run_lane("xcodeproj: '#{path}', format: 'yaml'") }.to raise_error(FastlaneCore::Interface::FastlaneError, /correct format/)
      end
    end
  end

  describe 'metadata' do
    it 'supports iOS and macOS only' do
      expect(described_class.is_supported?(:ios)).to be(true)
      expect(described_class.is_supported?(:mac)).to be(true)
      expect(described_class.is_supported?(:android)).to be(false)
    end

    it 'has a description and authors' do
      expect(described_class.description).not_to be_empty
      expect(described_class.authors).to eq(["caselett"])
    end

    it 'exposes :xcodeproj and :format options' do
      expect(described_class.available_options.map(&:key)).to eq(%i[xcodeproj format])
    end
  end
end
