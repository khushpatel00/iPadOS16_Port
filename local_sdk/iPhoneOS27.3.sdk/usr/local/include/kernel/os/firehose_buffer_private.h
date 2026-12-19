/*
 * Minimal firehose_buffer_private.h for XNU T7001 build
 * This is a stub to allow compilation without the full KDK
 */

#ifndef _OS_FIREHOSE_BUFFER_PRIVATE_H_
#define _OS_FIREHOSE_BUFFER_PRIVATE_H_

#include <stdint.h>
#include <mach/mach_types.h>
#include <firehose/firehose_types_private.h>

#define FIREHOSE_BUFFER_KERNEL_DEFAULT_CHUNK_COUNT 64
#define FIREHOSE_BUFFER_KERNEL_CHUNK_COUNT 64
#define FIREHOSE_BUFFER_KERNEL_DEFAULT_IO_PAGES 16

__BEGIN_DECLS

extern void *__firehose_buffer_create(size_t *size);
extern void __firehose_buffer_push_to_logd(firehose_buffer_t fb, bool for_io);
extern firehose_tracepoint_t __firehose_buffer_tracepoint_reserve(uint64_t stamp, uint32_t stream, uint16_t pubsize, uint16_t privsize, uint8_t **privptr);
extern void __firehose_buffer_tracepoint_flush(firehose_tracepoint_t ft, firehose_tracepoint_id_u ftid);

__END_DECLS

#endif /* _OS_FIREHOSE_BUFFER_PRIVATE_H_ */
