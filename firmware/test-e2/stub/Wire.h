#pragma once
#include <Arduino.h>
struct TwoWire { void setSDA(int){} void setSCL(int){} void begin(){} }; static TwoWire Wire, Wire1;
