import processing.serial.*;
import java.awt.event.KeyEvent;
import java.io.IOException;

Serial myPort;

String distance="";
String data="";
String noObject;
String angle="";
float pixsDistance;
int iAngle, iDistance;
int index1=0;
int index2=0;
boolean showCM = true; // toggle units cm/inch

PFont hudFont;

void setup() {
  size(1280,720,P2D);
  smooth();
  
  myPort = new Serial(this,"COM7", 9600);
  myPort.bufferUntil('.');
  
  hudFont = createFont("Arial Bold", 20); // You can replace with Orbitron.ttf for futuristic font
  textFont(hudFont);
}

void draw() {
  // background fade effect
  noStroke();
  fill(0, 30); 
  rect(0,0,width,height);
  
  // Draw radar
  drawRadar();
  drawLine();
  drawObject();
  drawHUD();
}

void serialEvent (Serial myPort) { 
  data = myPort.readStringUntil('.');
  data = data.substring(0,data.length()-1);

  index1 = data.indexOf(',');
  angle= data.substring(0, index1); 
  distance= data.substring(index1+1, data.length()); 

  iAngle = int(angle);
  iDistance = int(distance);
}

void drawRadar() {
  pushMatrix();
  translate(width/2,height-height*0.074);
  strokeWeight(2);
  
  // Gradient-style rings
  for(int r=1; r<=4; r++){
    stroke(0, 255-(r*40), 100+r*30);
    noFill();
    arc(0,0,(width-width*0.15*r),(width-width*0.15*r),PI,TWO_PI);
  }
  
  // Angle lines
  stroke(0,255,150);
  line(-width/2,0,width/2,0);
  for(int a=30; a<=150; a+=30){
    line(0,0,(-width/2)*cos(radians(a)),(-width/2)*sin(radians(a)));
  }
  popMatrix();
}

void drawObject() {
  pushMatrix();
  translate(width/2,height-height*0.074);
  pixsDistance = iDistance*((height-height*0.1666)*0.025);
  
  if(iDistance<40){
    for(int glow=12; glow>0; glow--){
      stroke(255,50,50, 255/(glow+2));
      strokeWeight(glow);
      line(
        pixsDistance*cos(radians(iAngle)), 
        -pixsDistance*sin(radians(iAngle)), 
        (width-width*0.505)*cos(radians(iAngle)), 
        -(width-width*0.505)*sin(radians(iAngle))
      );
    }
  }
  popMatrix();
}

void drawLine() {
  pushMatrix();
  translate(width/2,height-height*0.074);
  strokeWeight(3);
  stroke(0,255,0);
  line(0,0,(height-height*0.12)*cos(radians(iAngle)),-(height-height*0.12)*sin(radians(iAngle)));
  popMatrix();
}

void drawHUD() {
  pushMatrix();
  fill(0,180);
  noStroke();
  rect(0, height-height*0.1, width, height*0.1);
  
  fill(0,255,150);
  textAlign(LEFT);
  textSize(32);
  
  if(iDistance<40){
    noObject = "NextTechHc2.0";
  } else {
    noObject = "NO TARGET IN RANGE";
  }
  text(noObject, 50, height-20);
  
  textSize(22);
  String unitText = showCM ? (iDistance + " cm") : nf(iDistance*0.3937,1,1) + " in";
  text("Angle: " + iAngle + "° | Distance: " + unitText, width/2, height-20);
  
  popMatrix();
}

void keyPressed(){
  if(key == 's'){ // save snapshot
    saveFrame("radar-####.png");
  }
  if(key == 'c'){ // clear screen
    background(0);
  }
  if(key == 'm'){ // toggle units
    showCM = !showCM;
  }
}
