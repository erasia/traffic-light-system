 
class Button
  def initialize(x, y, width, height, label, color, font)
    @x, @y, @width, @height = x, y, width, height
    @label, @color, @font = label, color, font
  end

  def draw
    Gosu.draw_rect(@x, @y, @width, @height, Gosu::Color::WHITE)
    Gosu.draw_rect(@x + 2, @y + 2, @width - 4, @height - 4, @color)
    @font.draw_text(@label, @x + 15, @y + 5, 1, 1.0, 1.0, Gosu::Color::BLACK)
  end

  def clicked?(mx, my)
    mx.between?(@x, @x + @width) && my.between?(@y, @y + @height)
  end
end
