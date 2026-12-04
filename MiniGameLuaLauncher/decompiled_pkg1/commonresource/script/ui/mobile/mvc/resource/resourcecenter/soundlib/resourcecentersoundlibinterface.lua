function ResourceCenterSoundLibIsOpen()
  if ns_version == nil or ns_version.Custom_Audio_Switch == nil then
    return false
  end
  return check_apiid_ver_conditions(ns_version.Custom_Audio_Switch, false)
end

function ResourceCenterMidiIsOpen()
  if ns_version == nil or ns_version.Custom_Midi_Switch == nil then
    return false
  end
  return check_apiid_ver_conditions(ns_version.Custom_Midi_Switch, false)
end

function ResourceCenterMidiEntryIsOpen()
  if ns_version == nil or ns_version.Custom_Midi_Entry_Switch == nil then
    return false
  end
  return check_apiid_ver_conditions(ns_version.Custom_Midi_Entry_Switch, false)
end

function ResourceCenterIsShowSoundLib()
  local audioOpen = ResourceCenterSoundLibIsOpen()
  local midiOpen = ResourceCenterMidiEntryIsOpen()
  return audioOpen or midiOpen
end
