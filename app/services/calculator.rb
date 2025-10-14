# app/services/calculator.rb
class Calculator
  class CalculatorError < StandardError; end

  def add(a, b)   = a + b
  def sub(a, b)   = a - b
  def mul(a, b)   = a * b
  def div(a, b)
    raise CalculatorError, "Division by zero" if b == 0
    a.to_f / b
  end
  def pow(a, b)   = a**b
  def sqrt(a)
    raise CalculatorError, "Negative number" if a < 0
    Math.sqrt(a)
  end

  # Evaluate a safe arithmetic expression (numbers and + - * / ^ parentheses)
  # NOTE: it's relatively safe because it only allows digits, dot, spaces, parentheses, and operators.
  def evaluate_expression(str)
    sanitized = sanitize_expression(str)
    # replace ^ with ** for Ruby exponent
    sanitized = sanitized.gsub("^", "**")
    begin
      result = eval(sanitized)
      result
    rescue SyntaxError, StandardError => e
      raise CalculatorError, "Invalid expression: #{e.message}"
    end
  end

  private

  def sanitize_expression(str)
    # allow digits, decimal point, spaces, parentheses, + - * / and ^
    unless str =~ /\A[0-9\.\s\+\-\*\/\^\(\)]+\z/
      raise CalculatorError, "Expression contains invalid characters"
    end
    str
  end
end
