local MiniUIUploadMapAskDlgView = Class("MiniUIUploadMapAskDlgView")

function MiniUIUploadMapAskDlgView:init(_param)
  if not self.rootNode then
    return
  end
  local config = GetInst("UploadMapMgr"):GetUploadMapConfig()
  local limitSize = 0
  if config and config.new_map then
    limitSize = config.new_map.size_limited or 10
  end
  self.lab_content = self.rootNode:getChildByPath("t_content")
  self.lab_content:setText(GetS(55150, _param and _param.uploadCount or 0, limitSize))
  self.btn_confirm = self.rootNode:getChildByPath("btn_confirm")
  self.btn_cancel = self.rootNode:getChildByPath("btn_cancelupload")
  self.btn_close = self.rootNode:getChildByPath("btn_close")
  self.rootNode:SetFrameStrata(FS_HIGH)
  self.rootNode:SetFrameLevel(7000)
  self:registerEventCallbacks()
end

function MiniUIUploadMapAskDlgView:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_confirm, UIEventType_Click, function(obj, context)
    if self.owner.onClick then
      self.owner:onClick("left")
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_cancel, UIEventType_Click, function(obj, context)
    if self.owner.onClick then
      self.owner:onClick("right")
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_close, UIEventType_Click, function(obj, context)
    if self.owner.onClick then
      self.owner:onClick("right")
    end
  end)
end
