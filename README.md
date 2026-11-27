# convert_xcodeproj plugin

A [fastlane](https://fastlane.tools) plugin that converts an Xcode project between the `pbxproj` and `xcproj` (JSON) formats.

## Install

```bash
fastlane add_plugin convert_xcodeproj
```

## Usage

```ruby
# Switch to the other format (auto-detected)
convert_xcodeproj

# Convert a specific project to a specific format
convert_xcodeproj(xcodeproj: "MyApp.xcodeproj", format: "xcproj")
```

## Options

| Option      | Description                                                                 | Default                          |
|-------------|-----------------------------------------------------------------------------|----------------------------------|
| `xcodeproj` | Path to the `.xcodeproj`. Env: `FL_CONVERT_XCODEPROJ`                       | The `.xcodeproj` in the current folder |
| `format`    | `pbxproj` (or `default`), `xcproj` (or `json`)                              | The opposite of the current format |

## Run tests

```bash
bundle install
bundle exec rspec
```

## License

MIT
