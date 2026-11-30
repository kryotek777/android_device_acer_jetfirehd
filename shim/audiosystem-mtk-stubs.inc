
// ---- BEGIN jetfirehd MTK AudioSystem stubs ----------------------------------------------------
// MTK's audio.primary.mt8163 HAL calls voice-unlock extensions that MTK added to android::AudioSystem.
// AOSP's libmedia lacks them, so dlopen(audio.primary.mt8163.so) fails ("cannot locate symbol").
// These stubs only need to exist and return neutral values; they run only if voice unlock / VOW is used.
// asm labels give them the exact mangled names the HAL imports, without touching AudioSystem.h.
extern "C" {
#define MTK_STUB(ret, cname, args, mangled) \
    __attribute__((visibility("default"), used)) ret cname args __asm__(mangled); \
    ret cname args
MTK_STUB(int,   jf_ReadRefFromRing,          (void*, unsigned int, void*), "_ZN7android11AudioSystem15ReadRefFromRingEPvjS1_")      { return 0; }
MTK_STUB(int,   jf_SetVoiceUnlockSRC,        (unsigned int, unsigned int), "_ZN7android11AudioSystem17SetVoiceUnlockSRCEjj")       { return 0; }
MTK_STUB(int,   jf_stopVoiceUnlockDL,        (void),                       "_ZN7android11AudioSystem17stopVoiceUnlockDLEv")        { return 0; }
MTK_STUB(int,   jf_startVoiceUnlockDL,       (void),                       "_ZN7android11AudioSystem18startVoiceUnlockDLEv")       { return 0; }
MTK_STUB(int,   jf_GetVoiceUnlockULTime,     (void*),                      "_ZN7android11AudioSystem20GetVoiceUnlockULTimeEPv")    { return 0; }
MTK_STUB(int,   jf_GetVoiceUnlockDLLatency,  (void),                       "_ZN7android11AudioSystem23GetVoiceUnlockDLLatencyEv")  { return 0; }
MTK_STUB(void*, jf_getVoiceUnlockDLInstance, (void),                       "_ZN7android11AudioSystem24getVoiceUnlockDLInstanceEv") { return 0; }
MTK_STUB(int,   jf_freeVoiceUnlockDLInstance,(void),                       "_ZN7android11AudioSystem25freeVoiceUnlockDLInstanceEv"){ return 0; }
#undef MTK_STUB
}
// ---- END jetfirehd MTK AudioSystem stubs ------------------------------------------------------
