# test/services/calculator_test.rb
require "test_helper"
require_relative "../../app/services/calculator"

class CalculatorTest < ActiveSupport::TestCase
  def setup
    @calc = Calculator.new
  end

  test "basic add/sub/mul/div" do
    assert_equal 5, @calc.add(2,3)
    assert_equal(-1, @calc.sub(2,3))
    assert_equal 6, @calc.mul(2,3)
    assert_in_delta 2.5, @calc.div(5,2), 0.0001
  end

  test "division by zero raises" do
    assert_raises(Calculator::CalculatorError) { @calc.div(1,0) }
  end

  test "expression evaluation" do
    assert_equal 7, @calc.evaluate_expression("1+2*3")
    assert_equal 25, @calc.evaluate_expression("(2+3)^2")
  end

  test "invalid expression rejected" do
    assert_raises(Calculator::CalculatorError) { @calc.evaluate_expression("system('rm -rf /')") }
  end
end
