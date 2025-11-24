# SetBit Ruby SDK - Development Guide

## Setup

```bash
cd sdk/setbit-ruby

# Install dependencies
bundle install
```

## Running Tests

```bash
# Run all tests
bundle exec rspec

# Run specific test file
bundle exec rspec spec/client_spec.rb

# Run with verbose output
bundle exec rspec --format documentation

# Run with coverage (if SimpleCov is added)
COVERAGE=true bundle exec rspec
```

## Code Quality

### Linting

```bash
# Run RuboCop
bundle exec rubocop

# Auto-fix issues
bundle exec rubocop -a

# Check specific files
bundle exec rubocop lib/setbit/client.rb
```

### Documentation

```bash
# Generate YARD documentation
bundle exec yard doc

# View documentation
open doc/index.html
```

## Building the Gem

```bash
# Build the gem
gem build setbit.gemspec

# This creates: setbit-0.1.0.gem
```

## Testing the Gem Locally

```bash
# Install locally
gem install ./setbit-0.1.0.gem

# Test in irb
irb
> require 'setbit'
> client = SetBit::Client.new(api_key: "pk_test")
```

## Publishing to RubyGems

### First Time Setup

```bash
# Create RubyGems account at https://rubygems.org

# Get your API key
curl -u your_username https://rubygems.org/api/v1/api_key.yaml > ~/.gem/credentials
chmod 0600 ~/.gem/credentials
```

### Publishing

```bash
# Build and publish
gem build setbit.gemspec
gem push setbit-0.1.0.gem
```

### Using Rake

```bash
# Build
bundle exec rake build

# Build and push to RubyGems
bundle exec rake release
```

## Versioning

Version is defined in `lib/setbit/version.rb`:

```ruby
module SetBit
  VERSION = "0.1.0"
end
```

Follow [Semantic Versioning](https://semver.org/):
- MAJOR: Breaking changes
- MINOR: New features (backwards compatible)
- PATCH: Bug fixes

## Release Checklist

- [ ] Update version in `lib/setbit/version.rb`
- [ ] Update `CHANGELOG.md` with changes
- [ ] Run full test suite: `bundle exec rspec`
- [ ] Run linter: `bundle exec rubocop`
- [ ] Build gem: `gem build setbit.gemspec`
- [ ] Test gem locally
- [ ] Create git tag: `git tag v0.1.0`
- [ ] Push to GitHub: `git push --tags`
- [ ] Publish to RubyGems: `gem push setbit-0.1.0.gem`
- [ ] Create GitHub release with changelog

## Project Structure

```
setbit-ruby/
├── lib/
│   ├── setbit.rb              # Main entry point
│   └── setbit/
│       ├── client.rb          # Client implementation
│       ├── errors.rb          # Custom exceptions
│       ├── utils.rb           # Helper utilities
│       └── version.rb         # Version constant
├── spec/
│   ├── spec_helper.rb         # RSpec configuration
│   ├── client_spec.rb         # Client tests
│   └── utils_spec.rb          # Utils tests
├── setbit.gemspec             # Gem specification
├── Gemfile                    # Development dependencies
├── Rakefile                   # Rake tasks
├── README.md                  # User documentation
├── CHANGELOG.md              # Version history
├── LICENSE                    # MIT License
├── example.rb                 # Usage examples
├── .rubocop.yml              # Linting rules
├── .rspec                     # RSpec config
└── .gitignore                # Git ignore rules
```

## Continuous Integration

### GitHub Actions (Example)

Create `.github/workflows/ci.yml`:

```yaml
name: CI

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        ruby: ['2.6', '2.7', '3.0', '3.1', '3.2']
    steps:
      - uses: actions/checkout@v3
      - uses: ruby/setup-ruby@v1
        with:
          ruby-version: ${{ matrix.ruby }}
          bundler-cache: true
      - run: bundle exec rspec
      - run: bundle exec rubocop
```

## Common Tasks

### Add New Method

1. Add method to `lib/setbit/client.rb`
2. Add tests to `spec/client_spec.rb`
3. Update README with examples
4. Run tests: `bundle exec rspec`

### Fix Bug

1. Add failing test that reproduces bug
2. Fix the bug
3. Verify test passes
4. Update CHANGELOG

### Update Dependencies

```bash
# Update Gemfile.lock
bundle update

# Check for outdated gems
bundle outdated
```

## Support

- Report bugs: https://github.com/setbit/setbit-ruby/issues
- Documentation: https://docs.setbit.io
- Email: support@setbit.io
