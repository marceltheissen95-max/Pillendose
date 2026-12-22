#pragma once
#include <cstring>
extern unsigned char EE[256];
struct EEc { void begin(int){} void commit(){} template<class T> void put(int a, const T&t){ memcpy((void*)(EE+a),(const void*)&t,sizeof t);} template<class T> void get(int a, T&t){ memcpy((void*)&t,(const void*)(EE+a),sizeof t);} }; static EEc EEPROM;
