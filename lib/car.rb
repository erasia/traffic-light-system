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
    if (light_state == :red || light_state == :yellow) &&
       (@y - HEIGHT) <= stop_line + 5 && @y >= stop_line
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
 
