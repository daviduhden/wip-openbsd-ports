/*
 * Static replacement for unix-time's configure-generated cbits/config.h on
 * OpenBSD. patch-unix-time_cabal changes the package to build-type Simple and
 * the port's post-patch script installs this file into the extracted package
 * tree.
 *
 * OpenBSD provides strftime_l and timegm and exposes tm_gmtoff/tm_zone in
 * struct tm, but its strptime does not take a locale argument, so
 * HAVE_STRPTIME_L is 0. Keep the chat and mq copies identical.
 */
#ifndef UNIX_TIME_CONFIG_H
#define UNIX_TIME_CONFIG_H

#define HAVE_STRFTIME_L 1
#define HAVE_STRPTIME_L 0
#define HAVE_STRUCT_TM_TM_GMTOFF 1
#define HAVE_STRUCT_TM_TM_ZONE 1
#define HAVE_TIMEGM 1

#endif
