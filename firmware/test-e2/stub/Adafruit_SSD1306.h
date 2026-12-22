#pragma once
// Prüft nebenbei, ob jeder Text auf das Display passt
#include <Arduino.h>
#include <Wire.h>
#define SSD1306_WHITE 1
#define SSD1306_BLACK 0
#define SSD1306_SWITCHCAPVCC 2
extern std::set<std::string> tooLong; extern std::string screen;
struct Adafruit_SSD1306 { int sz=1,x=0,y=0; Adafruit_SSD1306(int,int,TwoWire*,int){} bool begin(int,int){return true;} void cp437(bool){} void setTextWrap(bool){} void clearDisplay(){ screen.clear(); } void display(){} void dim(bool){} void invertDisplay(bool){}
 void fillRect(int,int,int,int,int){} void setTextSize(int s){sz=s;} void setTextColor(int){} void setCursor(int a,int b){x=a;y=b;} void print(const char*s){ screen += s; screen += '|'; int n=strlen(s); if (n && (x<0 || y<0 || x+n*6*sz-sz>128 || y+7*sz>64)) tooLong.insert(s);} };
