#pragma once
#include <Arduino.h>
#include <set>
#define ST77XX_BLACK 0
#define ST77XX_WHITE 0xFFFF
#define ST77XX_RED 0xF800
#define ST77XX_GREEN 0x07E0
#define ST77XX_YELLOW 0xFFE0
extern std::set<std::string> tooLong; extern std::string screen;
struct Adafruit_ST7789 { int sz=1,x=0; Adafruit_ST7789(SPIClass*,int,int,int){} void init(int,int){} void setRotation(int){} void fillScreen(int){ screen.clear(); } void fillRect(int,int,int,int,int){} void invertDisplay(bool){}
 void setTextSize(int s){sz=s;} void setTextColor(int,int){} void setCursor(int a,int){x=a;} void print(const char*s){ screen += s; screen += '|'; if (x+(int)strlen(s)*6*sz-sz>320) tooLong.insert(s);} };
