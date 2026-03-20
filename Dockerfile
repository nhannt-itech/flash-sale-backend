FROM ruby:3.2.2-slim

# Install system dependencies
RUN apt-get update -qq && apt-get install -y \
    build-essential \
    libpq-dev \
    curl \
    git

WORKDIR /app

# FIX: Install the specific bundler version required by your Gemfile.lock
RUN gem install bundler -v 2.6.2

# Define Ruby/Bundler environment variables to prevent "command not found"
ENV BUNDLE_PATH=/app/vendor/bundle
ENV BUNDLE_BIN=/app/vendor/bundle/bin
ENV PATH="${BUNDLE_BIN}:${PATH}"

# Copy Gemfile first to leverage Docker layer caching
COPY Gemfile Gemfile.lock ./
# Optimization: install gems into the vendor folder
# FIX: Added --binstubs to ensure 'sidekiq' and 'rails' executables are created in BUNDLE_BIN
RUN bundle install --jobs 4 --retry 3 && bundle binstubs sidekiq

# Copy the rest of the application code
COPY . .

# Setup entrypoint to handle stale server.pid and environment prep
COPY entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]

EXPOSE 3000

# Default command to start Rails server
CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0"]