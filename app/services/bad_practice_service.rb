# app/services/bad_practice_service.rb
class BadPracticeService
  # 1. SECURITY: Hardcoded credentials (Static Analysis should flag this as a Secret)
  API_SECRET_KEY = "sk_test_51MzXy2LpQ9Z1R0Vj7B8N4M2Q"

  def initialize(user_input, password)
    @user_input = user_input
    @password = password
  end

  def process_data
    # 2. VULNERABILITY: SQL Injection
    # Directly interpolating user input into a query string is a major security hole.
    User.connection.execute("SELECT * FROM users WHERE username = '#{@user_input}' AND role = 'admin'")

    # 3. VULNERABILITY: Command Injection
    # Executing system commands using unvalidated user input.
    system("rm -rf /tmp/uploads/#{@user_input}")

    # 4. COGNITIVE COMPLEXITY: Deeply nested conditional logic
    # SonarQube calculates "Cognitive Complexity" - this is way too high.
    if @user_input.present?
      if @user_input.length > 5
        if @user_input.include?("admin")
          @user_input.each_char do |char|
            if char == "a"
              puts "Found an A"
              if 1 == 1
                # 5. CODE SMELL: Empty block and useless condition
              end
            end
          end
        end
      end
    end
  end

  # 6. BUG: Unused local variables
  def calculate_something
    unused_var_a = 100
    unused_var_b = 200
    result = 1 + 1
    result
  end

  # 7. DUPLICATION: Identical methods (SonarQube "Copy-Paste" detection)
  def sync_user_profile_to_external_service
    puts "Connecting to API..."
    sleep 2
    puts "Update successful"
  end

  def backup_user_profile_to_legacy_system
    puts "Connecting to API..."
    sleep 2
    puts "Update successful"
  end

  # 8. SECURITY: Use of 'eval' is extremely dangerous
  def dynamic_execution
    eval(@user_input)
  end

  # 9. CODE SMELL: Too many parameters (Greater than 7 usually triggers a smell)
  def create_complex_report(a, b, c, d, e, f, g, h, i)
    puts "This method has too many arguments"
  end
end
