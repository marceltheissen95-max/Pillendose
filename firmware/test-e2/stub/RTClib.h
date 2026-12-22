#pragma once
#include <ctime>
#include <Arduino.h>
#include <Wire.h>
struct TimeSpan { int32_t s; TimeSpan(int32_t x):s(x){} };
struct DateTime { time_t t; struct tm m; void f(){ gmtime_r(&t,&m);} DateTime(uint32_t u=0):t(u){f();} DateTime(const char*,const char*):t(1798000000){f();}
 DateTime(int y,int mo,int d,int h,int mi,int s){ struct tm q={}; q.tm_year=y-1900;q.tm_mon=mo-1;q.tm_mday=d;q.tm_hour=h;q.tm_min=mi;q.tm_sec=s; t=timegm(&q); f(); }
 int hour()const{return m.tm_hour;} int minute()const{return m.tm_min;} int day()const{return m.tm_mday;} int month()const{return m.tm_mon+1;} int year()const{return m.tm_year+1900;} int dayOfTheWeek()const{return m.tm_wday;}
 uint32_t unixtime()const{return t;} DateTime operator+(TimeSpan s)const{return DateTime((uint32_t)(t+s.s));} };
struct RTC_DS3231 { static uint32_t base; static bool lost; bool begin(TwoWire*){return true;} bool lostPower(){return lost;} void adjust(DateTime d){ lost = false; base = (uint32_t)d.t - (uint32_t)(W.us/1000000); } DateTime now(){ return DateTime(base + (uint32_t)(W.us/1000000)); } };
