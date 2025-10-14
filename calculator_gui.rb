require 'ruby2d'

set title: "🧠 Fatin’s Scientific Calculator", width: 420, height: 640, background: '#1E1E2E'

current_input = ""
memory_value = 0.0
history = []

display_text = Text.new('', x: 20, y: 30, size: 36, color: '#F8F8F2')
history_text = Text.new('', x: 20, y: 80, size: 18, color: '#A6ADC8')

# --- Button layout ---
buttons = [
  ['sin', 'cos', 'tan', '√', '^'],
  ['log', 'ln', 'π', 'e', '/'],
  ['7', '8', '9', '*', 'M+'],
  ['4', '5', '6', '-', 'M-'],
  ['1', '2', '3', '+', 'MR'],
  ['0', '.', '=', 'C', 'DEL']
]

button_size = 70
spacing = 10
start_x = 20
start_y = 140

def create_button(label, x, y, color)
  {
    shadow: Rectangle.new(x: x + 3, y: y + 3, width: 70, height: 70, color: '#0A0A0A'),
    rect: Rectangle.new(x: x, y: y, width: 70, height: 70, color: color),
    text: Text.new(label, x: x + 20, y: y + 25, size: 22, color: 'white')
  }
end

button_objects = []
buttons.each_with_index do |row, row_i|
  row.each_with_index do |label, col_i|
    x = start_x + col_i * (button_size + spacing)
    y = start_y + row_i * (button_size + spacing)
    color = case label
            when '=', '+', '-', '*', '/', '^', '√' then '#BB86FC'
            when 'C', 'DEL' then '#FF5C8A'
            when 'M+', 'M-', 'MR' then '#03DAC6'
            when 'sin', 'cos', 'tan', 'log', 'ln', 'π', 'e' then '#4CAF50'
            else '#333333'
            end
    button_objects << create_button(label, x, y, color).merge(label: label)
  end
end

def update_display(display_text, history_text, current_input, history)
  display_text.text = current_input
  history_text.text = history.last(3).join("\n")
end

def handle_button(label, current_input, memory_value, history, display_text, history_text)
  case label
  when '='
    begin
      exp = current_input
        .gsub('^', '**')
        .gsub('√', 'Math.sqrt')
        .gsub('sin', 'Math.sin')
        .gsub('cos', 'Math.cos')
        .gsub('tan', 'Math.tan')
        .gsub('log', 'Math.log10')
        .gsub('ln', 'Math.log')
        .gsub('π', Math::PI.to_s)
        .gsub('e', Math::E.to_s)

      result = eval(exp).to_f
      history << "#{current_input} = #{result}"
      current_input = result.to_s
    rescue ZeroDivisionError
      current_input = "Error (Div by 0)"
    rescue Exception
      current_input = "Error"
    end

  when 'C'
    current_input = ""
    history.clear

  when 'DEL'
    current_input = current_input.chop unless current_input.empty?

  when 'M+'
    begin
      memory_value += eval(current_input).to_f unless current_input.empty?
      current_input = "Stored → #{memory_value}"
    rescue
      current_input = "Error"
    end

  when 'M-'
    begin
      memory_value -= eval(current_input).to_f unless current_input.empty?
      current_input = "Stored → #{memory_value}"
    rescue
      current_input = "Error"
    end

  when 'MR'
    current_input = memory_value.to_s

  else
    # Prevent multiple operators in a row
    if ['+', '-', '*', '/', '^'].include?(label) && ['+', '-', '*', '/', '^'].include?(current_input[-1])
      current_input[-1] = label
    else
      current_input += label
    end
  end

  update_display(display_text, history_text, current_input, history)
  [current_input, memory_value]
end

# --- Mouse clicks ---
on :mouse_down do |event|
  button_objects.each do |btn|
    rect = btn[:rect]
    if event.x.between?(rect.x, rect.x + rect.width) && event.y.between?(rect.y, rect.y + rect.height)
      current_input, memory_value = handle_button(btn[:label], current_input, memory_value, history, display_text, history_text)
    end
  end
end

# --- Hover effects ---
on :mouse_move do |event|
  button_objects.each do |btn|
    rect = btn[:rect]
    if event.x.between?(rect.x, rect.x + rect.width) && event.y.between?(rect.y, rect.y + rect.height)
      rect.color = '#FFD166'
    else
      rect.color = case btn[:label]
                   when '=', '+', '-', '*', '/', '^', '√' then '#BB86FC'
                   when 'C', 'DEL' then '#FF5C8A'
                   when 'M+', 'M-', 'MR' then '#03DAC6'
                   when 'sin', 'cos', 'tan', 'log', 'ln', 'π', 'e' then '#4CAF50'
                   else '#333333'
                   end
    end
  end
end

# --- Keyboard input ---
on :key_down do |event|
  key = event.key
  valid_keys = ('0'..'9').to_a + ['+', '-', '*', '/', '.', '^', 'c', 'Return', 'Backspace']

  if valid_keys.include?(key)
    case key
    when 'Return'
      current_input, memory_value = handle_button('=', current_input, memory_value, history, display_text, history_text)
    when 'c'
      current_input, memory_value = handle_button('C', current_input, memory_value, history, display_text, history_text)
    when 'Backspace'
      current_input, memory_value = handle_button('DEL', current_input, memory_value, history, display_text, history_text)
    else
      current_input += key
      update_display(display_text, history_text, current_input, history)
    end
  end
end

show
