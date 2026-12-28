#include <assert.h>
#include <stdio.h>
#include "JTRecognitionDiagnostics.h"

int main(void) {
    JTRecognitionDiagnostics d = {0};
    JTDiagReset(&d);
    assert(atomic_load(&d.lastOutcome) == -1);
    JTDiagCountFrame(&d, JTRawContacts, 2);
    JTDiagCountFrame(&d, JTStateFilteredContacts, 1);
    JTDiagCountFrame(&d, JTPalmFilteredContacts, 1);
    JTDiagCountFrame(&d, JTRawContacts, 10);
    JTDiagCountFrame(&d, JTRawContacts, -1);
    assert(atomic_load(&d.frames[JTRawContacts][2]) == 1);
    assert(atomic_load(&d.frames[JTRawContacts][3]) == 1);
    assert(atomic_load(&d.frames[JTStateFilteredContacts][1]) == 1);
    assert(atomic_load(&d.frames[JTPalmFilteredContacts][1]) == 1);
    assert(atomic_load(&d.frames[JTRawContacts][0]) == 0);
    JTDiagCountState(&d, 4); JTDiagCountState(&d, 99);
    assert(atomic_load(&d.states[4]) == 1 && atomic_load(&d.states[8]) == 1);
    JTDiagCountCheck(&d, JTInvalidOtherXY);
    assert(atomic_load(&d.checks[JTInvalidOtherXY]) == 1);
    JTDiagCountFix(&d, JTFixSize); JTDiagCountFix(&d, JTFixPair);
    assert(atomic_load(&d.oneFix[JTFixSize]) == 1 && atomic_load(&d.lastOutcome) == JTFixSize);
    JTDiagCountFix(&d, JTFixLeft);
    assert(atomic_load(&d.lastOutcome) == JTFixLeft);
    atomic_store(&d.oneFixStage, 2);
    JTDiagReset(&d);
    assert(atomic_load(&d.frames[JTRawContacts][2]) == 0 &&
           atomic_load(&d.states[4]) == 0 && atomic_load(&d.oneFix[JTFixLeft]) == 0 &&
           atomic_load(&d.checks[JTInvalidOtherXY]) == 0);
    assert(atomic_load(&d.lastOutcome) == -1 && atomic_load(&d.oneFixStage) == 2);
    puts("recognition diagnostics tests passed (12 assertions)");
    return 0;
}
