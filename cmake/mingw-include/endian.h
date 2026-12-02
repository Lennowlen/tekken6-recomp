/*
 * <endian.h> shim for MinGW builds.
 *
 * Windows and MinGW do not ship the POSIX endian header, but the SDK's crypto
 * sources include it to learn the byte order. The compiler already knows the
 * answer, so the macros come straight from its builtins, and the conversion
 * helpers are the byte-swap builtins.
 */
#ifndef REX_MINGW_ENDIAN_H
#define REX_MINGW_ENDIAN_H

#include <stdint.h>

#if defined(__BYTE_ORDER__)
#define __LITTLE_ENDIAN __ORDER_LITTLE_ENDIAN__
#define __BIG_ENDIAN __ORDER_BIG_ENDIAN__
#define __PDP_ENDIAN __ORDER_PDP_ENDIAN__
#define __BYTE_ORDER __BYTE_ORDER__
#endif

#if !defined(__BYTE_ORDER) || (__BYTE_ORDER == __LITTLE_ENDIAN)

#define htobe16(x) __builtin_bswap16((uint16_t)(x))
#define htole16(x) ((uint16_t)(x))
#define be16toh(x) __builtin_bswap16((uint16_t)(x))
#define le16toh(x) ((uint16_t)(x))

#define htobe32(x) __builtin_bswap32((uint32_t)(x))
#define htole32(x) ((uint32_t)(x))
#define be32toh(x) __builtin_bswap32((uint32_t)(x))
#define le32toh(x) ((uint32_t)(x))

#define htobe64(x) __builtin_bswap64((uint64_t)(x))
#define htole64(x) ((uint64_t)(x))
#define be64toh(x) __builtin_bswap64((uint64_t)(x))
#define le64toh(x) ((uint64_t)(x))

#else

#define htobe16(x) ((uint16_t)(x))
#define htole16(x) __builtin_bswap16((uint16_t)(x))
#define be16toh(x) ((uint16_t)(x))
#define le16toh(x) __builtin_bswap16((uint16_t)(x))

#define htobe32(x) ((uint32_t)(x))
#define htole32(x) __builtin_bswap32((uint32_t)(x))
#define be32toh(x) ((uint32_t)(x))
#define le32toh(x) __builtin_bswap32((uint32_t)(x))

#define htobe64(x) ((uint64_t)(x))
#define htole64(x) __builtin_bswap64((uint64_t)(x))
#define be64toh(x) ((uint64_t)(x))
#define le64toh(x) __builtin_bswap64((uint64_t)(x))

#endif

#endif /* REX_MINGW_ENDIAN_H */
