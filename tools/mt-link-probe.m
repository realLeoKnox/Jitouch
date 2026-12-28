#import <Foundation/Foundation.h>

typedef const void *MTDeviceRef;
extern CFMutableArrayRef MTDeviceCreateList(void) __attribute__((weak_import));
extern void MTDeviceGetFamilyID(MTDeviceRef, int *) __attribute__((weak_import));

int main(void) {
    @autoreleasepool {
        if (MTDeviceCreateList == NULL || MTDeviceGetFamilyID == NULL) {
            puts("MultitouchSupport enumeration symbols unavailable");
            return 2;
        }
        CFMutableArrayRef devices = MTDeviceCreateList();
        if (devices == NULL) {
            puts("MultitouchSupport enumeration returned NULL");
            return 3;
        }
        CFIndex count = CFArrayGetCount(devices);
        printf("Multitouch devices: %ld\n", (long)count);
        for (CFIndex i = 0; i < count; ++i) {
            int family = -1;
            MTDeviceGetFamilyID(CFArrayGetValueAtIndex(devices, i), &family);
            printf("Device %ld family: %d\n", (long)i, family);
        }
        CFRelease(devices);
        if (count == 0) puts("No device: expected on a VM without a physical trackpad; not a hardware acceptance test");
    }
    return 0;
}
