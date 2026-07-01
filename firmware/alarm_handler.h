#ifndef ALARM_HANDLER_H
#define ALARM_HANDLER_H

#include <Arduino.h>

// Global alarm state shared with other modules
extern bool alarmMuted;

// Function prototypes
void initAlarmSystem();
void triggerLocalBuzzer(int times);

#endif
