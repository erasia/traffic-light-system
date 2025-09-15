 
class TrafficLight
  attr_reader :state

  def initialize
    @state = :red
    @last_switch = Gosu.milliseconds
    @running = true
  end

  def update
    return unless @running
    now = Gosu.milliseconds
    case @state
    when :red
      switch_to(:yellow, now) if now - @last_switch > 3000
    when :yellow
      switch_to(:green, now) if now - @last_switch > 2000
    when :green
      switch_to(:red, now) if now - @last_switch > 3000
    end
  end

  def draw
    Gosu.draw_rect(30, 50, 60, 180, Gosu::Color::GRAY)
    draw_light(60, 80, 20, :red)
    draw_light(60, 140, 20, :yellow)
    draw_light(60, 200, 20, :green)
  end

  def stop
    @running = false
    @state = :red
  end

  def go
    @running = true
    @last_switch = Gosu.milliseconds
    @state = :green
  end

  private

  def switch_to(color, now)
    @state = color
    @last_switch = now
  end

  def draw_light(x, y, radius, color)
    active = (@state == color)
    c = case color
        when :red    then active ? Gosu::Color::RED    : Gosu::Color::GRAY
        when :yellow then active ? Gosu::Color::YELLOW : Gosu::Color::GRAY
        when :green  then active ? Gosu::Color::GREEN  : Gosu::Color::GRAY
        end
    steps = 32
    angle_step = 2 * Math::PI / steps
    steps.times do |i|
      angle1, angle2 = i * angle_step, (i + 1) * angle_step
      x1, y1 = x + Math.cos(angle1) * radius, y + Math.sin(angle1) * radius
      x2, y2 = x + Math.cos(angle2) * radius, y + Math.sin(angle2) * radius
      Gosu.draw_triangle(x, y, c, x1, y1, c, x2, y2, c)
    end
  end
end
