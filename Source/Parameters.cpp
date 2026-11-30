#include "Parameters.h"

namespace dm::plugin::params {

juce::String decibelText(float db) {
  // Anything that rounds to zero comes out as "0.0". A readout would show
  // "-0.0" as a stray minus.
  const auto tenths = juce::roundToInt(db * 10.0f);
  return juce::String((float)tenths / 10.0f, 1);
}

juce::AudioProcessorValueTreeState::ParameterLayout createLayout() {
  juce::AudioProcessorValueTreeState::ParameterLayout layout;

  const auto decibels = juce::AudioParameterFloatAttributes()
                            .withLabel("dB")
                            .withStringFromValueFunction(
                                [](float v, int) { return decibelText(v); });

  layout.add(std::make_unique<juce::AudioParameterFloat>(
      juce::ParameterID{driveId, 1}, "Input",
      juce::NormalisableRange<float>(kDriveMinDb, kDriveMaxDb, 0.1f), 0.0f,
      decibels));

  layout.add(std::make_unique<juce::AudioParameterFloat>(
      juce::ParameterID{outputId, 1}, "Output",
      juce::NormalisableRange<float>(kOutputMinDb, kOutputMaxDb, 0.1f), 0.0f,
      decibels));

  layout.add(std::make_unique<juce::AudioParameterBool>(
      juce::ParameterID{autoGainId, 1}, "Auto gain", false));

  layout.add(std::make_unique<juce::AudioParameterBool>(
      juce::ParameterID{deltaId, 1}, "Delta", false));

  return layout;
}

} // namespace dm::plugin::params
