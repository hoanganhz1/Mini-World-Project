local PreviewStateModel = {GuideIndex = 0}
_G.PreviewStateModel = PreviewStateModel

function PreviewStateModel:onPreviewFinish()
  self.data.body:stopAllAnim()
end

function PreviewStateModel:startPlayingPreviewData()
  self.data.body:playAnimBySeqId(self.define.RECORDING_SEQUENCE_ID)
end

function PreviewStateModel:getGuideSettingKeyName()
  return "PreviewGuideBoolean"
end

function PreviewStateModel:getMaxGuidancePage()
  return self.define.MAX_PREVIEW_GUIDANCE_PAGE
end
