// What a host calls to make the plugin. The build gives each plugin its
// machine as DM_MACHINE, Console, Cassette or Preamp.

#include "PluginProcessor.h"

#ifndef DM_MACHINE
#error "DM_MACHINE names the plugin's machine: Console, Cassette or Preamp"
#endif

juce::AudioProcessor *JUCE_CALLTYPE createPluginFilter() {
  return new dm::plugin::MachineProcessor(dm::ClipType::DM_MACHINE);
}
