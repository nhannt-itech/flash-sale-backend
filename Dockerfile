FROM ruby:3.2.2-slim

# Cài đặt các dependencies hệ thống
RUN apt-get update -qq && apt-get install -y \
    build-essential \
    libpq-dev \
    curl \
    git

WORKDIR /app

# Copy Gemfile và cài đặt trước để tận dụng cache của Docker
COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY . .

# Script để xử lý lỗi server.pid khi restart container
COPY entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]

EXPOSE 3000
CMD ["rails", "server", "-b", "0.0.0.0"]