// A dynamic list that stores all Fish and Food objects
ArrayList<Fish> fishes;
ArrayList<Food> foodList;

// A flag that determines whether the aquarium background is Day(Light Blue) or Night (Dark Blue)
boolean isDay = true;

// 
void setup() {
  
  // Declare size of the window
  size(1000, 800);
  
  // Declare fish and food list
  fishes = new ArrayList<Fish>();
  foodList = new ArrayList<Food>();
  
  // Creates a random sized fish 15 times and places each fish at a random location within the window
  for (int i = 0; i < 15; i++) {
    fishes.add(new Fish(random(width), random(height)));
  }
}

// Changes background based on weather it is day or night time
void draw() {
  // If it is day time, it sets a sky blue background
  if (isDay) {
    background(135, 206, 250); 
  // Otherwise it sets a dark blue background
  } else {
    background(10, 20, 50); 
  }
  
  
  for (int i = foodList.size()-1; i >= 0; i--) {  // Loops backwards so removing food from the list doesn't break the loop
    // Gets current food object
    Food f = foodList.get(i);
    // Draws food to screen
    f.display();
    // Removes food from screen if it has been eaten
    if (f.eaten) foodList.remove(i);
  }
  
  // Loops through each fish and updates it's energy bar based on movement and amount of food eaten
  for (Fish f : fishes) {
    f.update(foodList);
    f.display();
  }
}

// Drops piece of food, everytime the mouse is clicked
void mousePressed() {
  foodList.add(new Food(mouseX, mouseY));
}

// When the 'd' key is pressed it toggles between day (sky blue screen) and night (dark blue screen)
void keyPressed() {
  if (key == 'd' || key == 'D') {
    isDay = !isDay;
  }
}

// Defines how the fish should act and look
class Fish {
  
  // Declare Position and Velocity(speed) variables
  PVector pos, vel;
  
  // Declare size, hunger, and body color variables
  float size;
  float hunger;
  color bodyColor;
  
 
  Fish(float x, float y) {
    // Set's fish starting position
    pos = new PVector(x, y);
    // Sets random movement direction
    vel = PVector.random2D();
    // Sets random fish size (between 20 - 40 pixels)
    size = random(20, 40);
    // Starts with full hunger
    hunger = 100;
    // Set's fish bofy color as a random bright color
    bodyColor = color(random(100,255), random(100,255), random(100,255));
  }
  
  // As time passes hunger decreases
  void update(ArrayList<Food> foods) {
    hunger -= 0.05;
    if (hunger < 0) hunger = 0;
    
    // If the mouse is within 100 pixels of the fish, the fish moves away
    PVector mouse = new PVector(mouseX, mouseY);
    if (PVector.dist(pos, mouse) < 100) {
      PVector away = PVector.sub(pos, mouse);
      away.setMag(0.5);
      vel.add(away);
    }
    
    // Finds the closest food item and updates each time a closer piece is found
    Food nearest = null;
    float record = Float.MAX_VALUE;
    for (Food f : foods) {
      float d = PVector.dist(pos, f.pos);
      if (d < record) {
        record = d;
        nearest = f;
      }
    }
    
    // Moves towards the nearest food
    if (nearest != null) {
      PVector dir = PVector.sub(nearest.pos, pos);
      dir.setMag(0.2 + (100-hunger)/500); // more hungry → faster
      vel.add(dir);
      if (record < size/2) {
        nearest.eaten = true;
        hunger = 100;
      }
    }
    
    // If it gets close to the wall (edge of window) it moves back inside
    if (pos.x < 20) vel.x += 0.5;
    if (pos.x > width-20) vel.x -= 0.5;
    if (pos.y < 20) vel.y += 0.5;
    if (pos.y > height-20) vel.y -= 0.5;
    
    // Limits spped to 2 pixels per frame and updates position by velocity
    vel.limit(2);
    pos.add(vel);
  }
  
  // Draws body and tail of fish and allows fish to rotate using pushMatrix() and popMatrix()
  void display() {
    pushMatrix();
    translate(pos.x, pos.y);
    float angle = atan2(vel.y, vel.x);
    rotate(angle);
    fill(bodyColor);
    noStroke();
    ellipse(0, 0, size, size/2);
    // tail
    triangle(-size/2, 0, -size, -size/4, -size, size/4);
    popMatrix();
    
    // Draws a samll rectangle above the fish, width shows hunger level
    fill(255,0,0);
    rect(pos.x - size/2, pos.y - size/1.5, size * (hunger/100.0), 4);
  }
}


class Food {
  // Declares food position and sets it as not eaten
  PVector pos;
  boolean eaten;
  
  //Stores food's position and set's as not eaten
  Food(float x, float y) {
    pos = new PVector(x, y);
    eaten = false;
  }
  
  // Displays small yellow circle for uneaten food
  void display() {
    if (!eaten) {
      fill(255, 204, 0);
      ellipse(pos.x, pos.y, 8, 8);
    }
  }
}
