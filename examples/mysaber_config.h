// Example configuration file for a 128-pixel main blade, 18-pixel secondary blade, 2 buttons, and a Proffieboard v3.
// DO NOT USE THIS CONFIGURATION FILE AS IS. It is an example only.
// Use the configuration file that came with your saber. See README.md for more information.

#ifdef CONFIG_TOP
#include "proffieboard_v3_config.h"
#define NUM_BLADES 2
#define NUM_BUTTONS 2
#define VOLUME 1000
const unsigned int maxLedsPerStrip = 128;
#define CLASH_THRESHOLD_G 5.0
#define ENABLE_AUDIO
#define ENABLE_MOTION
#define ENABLE_WS2811
#define ENABLE_SD
#define ENABLE_SERIAL
#define SAVE_STATE
#define SAVE_PRESET

#define ORIENTATION ORIENTATION_USB_TOWARDS_BLADE
#define DISABLE_DIAGNOSTIC_COMMANDS
#define FETT263_MULTI_PHASE

#define FETT263_TWIST_ON_NO_BM
#define FETT263_TWIST_ON
#define FETT263_TWIST_OFF
#define FETT263_STAB_ON_NO_BM
#define FETT263_STAB_ON

#define FETT263_SWING_ON_SPEED 700
#define FETT263_SWING_ON_NO_BM
#define FETT263_SWING_ON
#define FETT263_SWING_OFF

#define MOTION_TIMEOUT (3 * 60 * 1000)
#define FETT263_THRUST_ON
#define FETT263_THRUST_OFF
#define FETT263_MOTION_WAKE_POWER_BUTTON
#define FETT263_QUOTE_PLAYER_START_ON
#define ENABLE_SSD1306

// Max 20 characters
#define BLE_PASSWORD "your password"
// Max 32 characters.
#define BLE_NAME "Your Saber Name"
// Max 9 characters
#define BLE_SHORTNAME "Saber"
#endif

#ifdef CONFIG_PROP
#include "../props/saber_fett263_buttons.h"

#endif

#ifdef CONFIG_PRESETS
Preset presets[] = {
    {"AhsokaTM;common", "tracks/AhsokaTM.wav",
     StylePtr<InOutHelper<SimpleClash<Lockup<Blast<Green, White>, AudioFlicker<Green, White>>, White>, 300, 800>>(),
     StylePtr<InOutHelper<SimpleClash<Lockup<Blast<Green, White>, AudioFlicker<Green, White>>, White>, 300, 800>>(), "chungreen"},
    {"Graflex;common", "tracks/venus.wav",
     StylePtr<InOutHelper<SimpleClash<Lockup<Blast<Blue, White>, AudioFlicker<Blue, White>>, White>, 300, 800>>(),
     StylePtr<InOutHelper<SimpleClash<Lockup<Blast<Blue, White>, AudioFlicker<Blue, White>>, White>, 300, 800>>(), "chunblue"},
    {"Vader;common", "tracks/Vader.wav",
     StylePtr<InOutHelper<SimpleClash<Lockup<Blast<Red, White>, AudioFlicker<Red, White>>, White>, 400, 800>>(),
     StylePtr<InOutHelper<SimpleClash<Lockup<Blast<Red, White>, AudioFlicker<Red, White>>, White>, 400, 800>>(), "chunRed"}};
BladeConfig blades[] = {
    {0, WS281XBladePtr<128, bladePin, Color8::GRB, PowerPINS<bladePowerPin2, bladePowerPin3>>(),
     WS281XBladePtr<18, blade2Pin, Color8::GRB, PowerPINS<bladePowerPin4, bladePowerPin5>>(), CONFIGARRAY(presets)},
};
#endif

#ifdef CONFIG_BUTTONS
Button PowerButton(BUTTON_POWER, powerButtonPin, "pow");
Button AuxButton(BUTTON_AUX, auxPin, "aux");
#endif
