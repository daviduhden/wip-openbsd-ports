#ifndef UNIX_TIME_CONFIG_H
#define UNIX_TIME_CONFIG_H

/* OpenBSD has strftime_l but uses strptime without a locale argument. */
#define HAVE_STRFTIME_L 1
#define HAVE_STRPTIME_L 0
#define HAVE_STRUCT_TM_TM_GMTOFF 1
#define HAVE_STRUCT_TM_TM_ZONE 1
#define HAVE_TIMEGM 1

#endif
