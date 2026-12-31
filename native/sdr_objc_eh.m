/*
 * Minimal Objective-C exception bridge (`@try` / `@finally` / `@catch`) for `objc.sdr`.
 * Compiled only on Apple platforms (macOS / iOS / iOS Simulator).
 * Non-Apple platforms use the fallback stubs in `native/sdr_objc.c`.
 */

#import <Foundation/Foundation.h>
#import <objc/message.h>
#include <stdint.h>

extern void rc_unpin(int64_t handle);

void sdr_objc_try_finally(
    void (*body_tramp)(int64_t), int64_t body_handle,
    void (*finally_tramp)(int64_t), int64_t finally_handle
)
{
    @try {
        if (body_tramp != NULL) {
            body_tramp(body_handle);
        }
    } @finally {
        if (finally_tramp != NULL) {
            finally_tramp(finally_handle);
        }
        if (body_handle != 0) {
            rc_unpin(body_handle);
        }
        if (finally_handle != 0) {
            rc_unpin(finally_handle);
        }
    }
}

void sdr_objc_try_finally_block0(
    void *blk,
    void (*finally_tramp)(int64_t), int64_t finally_handle
)
{
    @try {
        if (blk != NULL) {
            void (^b)(void) = (__bridge void (^)(void))blk;
            b();
        }
    } @finally {
        if (finally_tramp != NULL) {
            finally_tramp(finally_handle);
        }
        if (finally_handle != 0) {
            rc_unpin(finally_handle);
        }
    }
}

int32_t sdr_objc_try_catch(
    void (*body_tramp)(int64_t), int64_t body_handle,
    void (*catch_tramp)(int64_t, void *), int64_t catch_handle
)
{
    int32_t caught = 0;
    @try {
        if (body_tramp != NULL) {
            body_tramp(body_handle);
        }
    } @catch (NSException *ex) {
        caught = 1;
        if (catch_tramp != NULL) {
            catch_tramp(catch_handle, (__bridge void *)ex);
        }
    } @finally {
        if (body_handle != 0) {
            rc_unpin(body_handle);
        }
        if (catch_handle != 0) {
            rc_unpin(catch_handle);
        }
    }
    return caught;
}

int32_t sdr_objc_try_catch_msg0(
    void *obj, void *sel,
    void (*catch_tramp)(int64_t, void *), int64_t catch_handle
)
{
    int32_t caught = 0;
    @try {
        if (obj != NULL && sel != NULL) {
            typedef void (*msg_fn)(id, SEL);
            ((msg_fn)objc_msgSend)((__bridge id)obj, (SEL)sel);
        }
    } @catch (NSException *ex) {
        caught = 1;
        if (catch_tramp != NULL) {
            catch_tramp(catch_handle, (__bridge void *)ex);
        }
    } @finally {
        if (catch_handle != 0) {
            rc_unpin(catch_handle);
        }
    }
    return caught;
}
