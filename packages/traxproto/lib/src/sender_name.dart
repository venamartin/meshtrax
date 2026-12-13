/// The most UTF-8 bytes a sender's name may take in a photo's or a Trex's
/// extras (meshtrax.proto, PhotoExtras and TrexExtras): as many as the radio
/// keeps of its own name, MeshCore's 32 less the 0 that ends it.
const int senderNameMaxBytes = 31;
