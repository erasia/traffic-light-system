require 'gosu'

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

  def stop; @running = false; @state = :red; end
  def go; @running = true; @last_switch = Gosu.milliseconds; @state = :green; end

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

class Car
  attr_reader :y

  WIDTH = 40
  HEIGHT = 80

  def initialize
    @x = 200 # centered on the road (lane middle)
    @y = 500
    @speed = 3
    @color = Gosu::Color.rgb(rand(256), rand(256), rand(256))
  end

  def update(light_state, front_car)
    stop_line = 50 # stop line at the top

    desired_speed = @speed

    # 🚦 Stop at red or yellow before crossing stop line
    if (light_state == :red || light_state == :yellow) && (@y - HEIGHT) <= stop_line + 5 && @y >= stop_line
      desired_speed = 0
    end

    # 🚘 Keep distance from car in front
    if front_car && (@y - HEIGHT - 10) < front_car.y
      desired_speed = 0
    end

    @y -= desired_speed
  end

  def draw
    Gosu.draw_rect(@x - WIDTH / 2, @y - HEIGHT, WIDTH, HEIGHT, @color)
  end

  def off_screen?
    @y < -HEIGHT
  end
end

class TrafficApp < Gosu::Window
  def initialize
    super 400, 500
    self.caption = "Traffic Lights System"

    @font = Gosu::Font.new(20)
    @traffic_light = TrafficLight.new
    @cars = []

    @stop_button = Button.new(30, 450, 80, 30, "Stop", Gosu::Color::RED, @font)
    @go_button   = Button.new(290, 450, 80, 30, "Go", Gosu::Color::GREEN, @font)

    @spawn_timer = 0
  end

  def update
    @traffic_light.update

    # Spawn cars periodically
    @spawn_timer += 1
    if @spawn_timer > 120
      @cars << Car.new
      @spawn_timer = 0
    end

    # Update cars with queue logic
    @cars.each_with_index do |car, i|
      front_car = (i > 0 ? @cars[i - 1] : nil)
      car.update(@traffic_light.state, front_car)
    end

    # Remove cars that passed
    @cars.reject!(&:off_screen?)
  end

  def draw
    # Road
    Gosu.draw_rect(120, 0, 160, 500, Gosu::Color::GRAY)

    # Stop line moved to top
    Gosu.draw_rect(120, 50, 160, 5, Gosu::Color::WHITE)

    @traffic_light.draw
    @cars.each(&:draw)
    @stop_button.draw
    @go_button.draw
  end

  def button_down(id)
    if id == Gosu::MS_LEFT
      if @stop_button.clicked?(mouse_x, mouse_y)
        @traffic_light.stop
      elsif @go_button.clicked?(mouse_x, mouse_y)
        @traffic_light.go
      end
    end
  end
end

TrafficApp.new.show
