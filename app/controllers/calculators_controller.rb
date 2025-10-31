class CalculatorsController < ApplicationController
  # Simple calculator controller supporting add, subtract, multiply, divide.
  # Actions: index, new, create, show, calculate (POST -> returns HTML or JSON)

  def index
    # Could list previous calculations - placeholder
  end

  def new
    # form for entering operands and operation
    @result = nil
  end

  def calculate
    # POST endpoint used by forms or API clients
    @result = calculate_from_params(params)
    respond_to do |format|
      # render the form page with the result so the user sees it on the same page
      format.html { render :new }
      format.json { render json: { result: @result } }
    end
  end

  private

  def calculate_from_params(p)
    # Accept either:
    # - a and b with op (backwards-compatible)
    # - numbers (text area) containing comma or newline separated numbers and op
    op = (p[:op] || p[:operation]).to_s.downcase

    if p[:numbers].present?
      # parse numbers from textarea: allow comma or newline separation
      nums = p[:numbers].to_s.split(/[,\n]+/).map(&:strip).reject(&:empty?)
      floats = nums.map { |s| Float(s) rescue nil }.compact
      return 'Error: no valid numbers provided' if floats.empty?

      case op
      when 'add', '+'
        floats.sum
      when 'subtract', '-', 'sub'
        # subtract left-to-right: e.g., a - b - c
        floats.reduce { |acc, n| acc - n }
      when 'multiply', '*', 'x', 'times'
        floats.reduce(1.0) { |acc, n| acc * n }
      when 'divide', '/'
        # divide left-to-right with zero check
        if floats[1..].any? { |n| n == 0 }
          return 'Error: division by zero'
        end
        floats.reduce { |acc, n| acc / n }
      else
        "Error: unknown operation '#{op}'"
      end
    else
      # backward-compatible single a/b behavior
      a = p[:a].to_f
      b = p[:b].to_f

      case op
      when 'add', '+'
        a + b
      when 'subtract', '-', 'sub'
        a - b
      when 'multiply', '*', 'x', 'times'
        a * b
      when 'divide', '/'
        return 'Error: division by zero' if b == 0
        a / b
      when ''
        a.nonzero? || b.nonzero? || 0
      else
        "Error: unknown operation '#{op}'"
      end
    end
  end
end
