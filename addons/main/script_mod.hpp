#define MAINPREFIX z
#define PREFIX grad_drones

#include "script_version.hpp"

#define VERSION MAJOR.MINOR.PATCHLVL-BUILD
#define VERSION_AR MAJOR,MINOR,PATCHLVL,BUILD

#define REQUIRED_VERSION 2.22
#define REQUIRED_CBA_VERSION { 3, 19, 0 }
#define REQUIRED_ACE_VERSION { 3, 21, 2 }

#define QMAIN_ADDON QUOTE(MAIN_ADDON)
#define QCOMPONENT QUOTE(COMPONENT)
#define QADDON QUOTE(ADDON)

#define EADDON(PVAR) DOUBLES(PREFIX,PVAR)
#define QEADDON(PVAR) QUOTE(EADDON(PVAR))

#define AUTHOR { "Bernhard aka b-mayr-1984" }
#define QAUTHOR QUOTE(AUTHOR)

// for disabling cache for all modules
// #define DISABLE_COMPILE_CACHE
