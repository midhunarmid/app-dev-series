# Pre-release checklist

## Build
- [ ] Version code and name bumped; changelog written
- [ ] Release build from CI, not a laptop; signed with the upload key (Play App Signing on)
- [ ] R8 on; mapping file / debug symbols uploaded for crash reports
- [ ] `debuggable` false; no test or staging URLs in the release build

## Quality
- [ ] All PR checks green on the release branch
- [ ] Tested on the oldest supported OS version and one small, slow device
- [ ] Offline, slow network and process death tried on the main flows
- [ ] Accessibility: TalkBack / VoiceOver on the main flow, large font size

## Store
- [ ] Release notes in every shipped language
- [ ] Screenshots current; data safety / privacy labels still accurate
- [ ] New permissions explained in the listing and in the app

## Safety net
- [ ] New features behind flags with safe defaults; kill switch tested
- [ ] Dashboards and alerts ready (crash-free, ANRs, key flows)
- [ ] Release plan shared; owner and backup on call for 48 h
- [ ] Not a Friday