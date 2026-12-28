// Count-only diagnostics. Never persist coordinates, contact IDs or event data.
#ifndef JTRecognitionDiagnostics_h
#define JTRecognitionDiagnostics_h
#include <stdatomic.h>
#include <stdint.h>
#include <stddef.h>

typedef enum {
    JTRawContacts, JTStateFilteredContacts, JTPalmFilteredContacts, JTContactStages
} JTContactStage;
typedef enum {
    JTFixHold, JTFixPair, JTFixBegin, JTFixRestTooShort, JTFixDrawingDistance,
    JTFixPairDistance, JTFixSize, JTFixMissingHeld, JTFixInvalidGeometry,
    JTFixReplacedContact, JTFixMovedHeld, JTFixMovedTap, JTFixDuration,
    JTFixWrongRelease, JTFixAmbiguous, JTFixUnexpectedCount, JTFixLeft, JTFixRight,
    JTFixReasonCount
} JTFixReason;
typedef enum {
    JTInvalidFirstXY, JTInvalidOtherXY, JTInvalidSize, JTInvalidIdentifier,
    JTDuplicateIdentifier, JTMoveResizeGate, JTDrawingGate, JTFrameDiagnosticCount
} JTFrameDiagnostic;

typedef struct {
    atomic_uint_fast64_t frames[JTContactStages][4]; // 0, 1, 2, 3+
    atomic_uint_fast64_t states[9]; // 0..7, unknown
    atomic_uint_fast64_t checks[JTFrameDiagnosticCount];
    atomic_uint_fast64_t oneFix[JTFixReasonCount];
    atomic_int lastOutcome; // -1: none, otherwise JTFixReason
    atomic_int oneFixStage;
} JTRecognitionDiagnostics;

static inline void JTDiagCountFrame(JTRecognitionDiagnostics *d, JTContactStage stage, int n) {
    if (n < 0) return;
    atomic_fetch_add_explicit(&d->frames[stage][n >= 3 ? 3 : n], 1, memory_order_relaxed);
}
static inline void JTDiagCountState(JTRecognitionDiagnostics *d, uint32_t state) {
    atomic_fetch_add_explicit(&d->states[state < 8 ? state : 8], 1, memory_order_relaxed);
}
static inline void JTDiagCountCheck(JTRecognitionDiagnostics *d, JTFrameDiagnostic check) {
    atomic_fetch_add_explicit(&d->checks[check], 1, memory_order_relaxed);
}
static inline void JTDiagCountFix(JTRecognitionDiagnostics *d, JTFixReason reason) {
    atomic_fetch_add_explicit(&d->oneFix[reason], 1, memory_order_relaxed);
    if (reason != JTFixHold && reason != JTFixPair)
        atomic_store_explicit(&d->lastOutcome, reason, memory_order_relaxed);
}
static inline void JTDiagReset(JTRecognitionDiagnostics *d) {
    for (int s=0; s<JTContactStages; ++s)
        for (int n=0; n<4; ++n) atomic_store_explicit(&d->frames[s][n], 0, memory_order_relaxed);
    for (int n=0; n<9; ++n) atomic_store_explicit(&d->states[n], 0, memory_order_relaxed);
    for (int n=0; n<JTFrameDiagnosticCount; ++n) atomic_store_explicit(&d->checks[n], 0, memory_order_relaxed);
    for (int n=0; n<JTFixReasonCount; ++n) atomic_store_explicit(&d->oneFix[n], 0, memory_order_relaxed);
    atomic_store_explicit(&d->lastOutcome, -1, memory_order_relaxed);
    // Do not reset recognizer state or click suppression.
}
#endif
