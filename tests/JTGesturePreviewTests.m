#import <Cocoa/Cocoa.h>
#import "GesturePreviewView.h"
int main(void) {
    @autoreleasepool {
        NSUInteger tested = 0;
        NSArray *catalog0 = @[@"One-Fix Left-Tap", @"One-Fix Right-Tap", @"One-Fix One-Slide", @"One-Fix Two-Slide-Up", @"One-Fix Two-Slide-Down", @"One-Fix-Press Two-Slide-Up", @"One-Fix-Press Two-Slide-Down", @"Two-Fix Index-Double-Tap", @"Two-Fix Middle-Double-Tap", @"Two-Fix Ring-Double-Tap", @"Two-Fix One-Slide-Up", @"Two-Fix One-Slide-Down", @"Two-Fix One-Slide-Left", @"Two-Fix One-Slide-Right", @"Three-Finger Tap", @"Three-Finger Click", @"Three-Finger Pinch-In", @"Three-Finger Pinch-Out", @"Three-Swipe-Up", @"Three-Swipe-Down", @"Three-Swipe-Left", @"Three-Swipe-Right", @"Four-Finger Tap", @"Four-Finger Click", @"Four-Swipe-Up", @"Four-Swipe-Down", @"Four-Swipe-Left", @"Four-Swipe-Right", @"Pinky-To-Index", @"Index-To-Pinky", @"Left-Side Scroll", @"Right-Side Scroll", @"Left-Side Volume Scrub", @"Right-Side Volume Scrub"];
        GesturePreviewView *view0 = [[GesturePreviewView alloc] initWithDevice:0];
        for (NSString *gesture in catalog0) {
            [view0 create:gesture forDevice:0];
            if (![view0 hasPreview]) { NSLog(@"Missing preview: %@", gesture); return 1; }
            [view0 showStaticFrame];
            [view0 startTimer];
            [view0 startTimer];
            [view0 stopTimer];
            tested++;
        }
        [view0 create:@"All Unassigned Gestures" forDevice:0];
        if ([view0 hasPreview]) return 2;
        [view0 create:@"Unexpected Imported Gesture" forDevice:0];
        if ([view0 hasPreview]) return 3;
        [view0 release];
        NSArray *catalog1 = @[@"Middle-Fix Index-Near-Tap", @"Middle-Fix Index-Far-Tap", @"Index-Fix Middle-Near-Tap", @"Index-Fix Middle-Far-Tap", @"Middle-Fix Index-Slide-Out", @"Middle-Fix Index-Slide-In", @"Index-Fix Middle-Slide-Out", @"Index-Fix Middle-Slide-In", @"Three-Swipe-Left", @"Three-Swipe-Right", @"Three-Swipe-Up", @"Three-Swipe-Down", @"Three-Finger Click", @"V-Shape", @"Middle Click", @"Two-Fix One-Slide-Up", @"Two-Fix One-Slide-Down", @"Two-Fix One-Slide-Left", @"Two-Fix One-Slide-Right", @"Thumb"];
        GesturePreviewView *view1 = [[GesturePreviewView alloc] initWithDevice:1];
        for (NSString *gesture in catalog1) {
            [view1 create:gesture forDevice:1];
            if (![view1 hasPreview]) { NSLog(@"Missing preview: %@", gesture); return 1; }
            [view1 showStaticFrame];
            [view1 startTimer];
            [view1 startTimer];
            [view1 stopTimer];
            tested++;
        }
        [view1 create:@"All Unassigned Gestures" forDevice:1];
        if ([view1 hasPreview]) return 2;
        [view1 create:@"Unexpected Imported Gesture" forDevice:1];
        if ([view1 hasPreview]) return 3;
        [view1 release];
        NSArray *catalog2 = @[@"A", @"B", @"C", @"D", @"E", @"F", @"G", @"H", @"J", @"K", @"L", @"M", @"N", @"O", @"P", @"Q", @"R", @"S", @"T", @"U", @"V", @"W", @"X", @"Y", @"Z", @"Up", @"Down", @"Left", @"Right", @"Left-Right", @"Right-Left", @"Up-Left", @"Up-Right", @"Left-Up", @"Right-Up", @"/ Up", @"/ Down", @"\\ Up", @"\\ Down"];
        GesturePreviewView *view2 = [[GesturePreviewView alloc] initWithDevice:0];
        for (NSString *gesture in catalog2) {
            [view2 create:gesture forDevice:0];
            if (![view2 hasPreview]) { NSLog(@"Missing preview: %@", gesture); return 1; }
            [view2 showStaticFrame];
            [view2 startTimer];
            [view2 startTimer];
            [view2 stopTimer];
            tested++;
        }
        [view2 create:@"All Unassigned Gestures" forDevice:0];
        if ([view2 hasPreview]) return 2;
        [view2 create:@"Unexpected Imported Gesture" forDevice:0];
        if ([view2 hasPreview]) return 3;
        [view2 release];
        printf("gesture preview coverage passed (%lu gestures)\n", (unsigned long)tested);
    }
    return 0;
}
