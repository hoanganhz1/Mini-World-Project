local npcDialogueFrameAutoGen = ClassEx("npcDialogueFrameAutoGen", ClassList.MiniUICommonNodeClass)
local npcDialogueFrameCtrl, npcDialogueFrameModel, npcDialogueFrameView = GetInst("MiniUIManager"):GetMVC("npcDialogueFrameAutoGen")

function newOpenNpcDialogueFrame(ge)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/c_ingame",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/adventure",
    "miniui/miniworld/c_login"
  })
  GetInst("MiniUIManager"):OpenUI("npcDialogueFrame", "miniui/miniworld/adventure", "npcDialogueFrameAutoGen", ge)
end

function npcDialogueFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("npcDialogueFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl.blockId = param.body.opendialogueinfo.itemid or 0
    self.ctrl.blockPos = {
      x = 0,
      y = 0,
      z = 0
    }
    self.ctrl.blockPos.x = param.body.opendialogueinfo.x or 0
    self.ctrl.blockPos.y = param.body.opendialogueinfo.y or 0
    self.ctrl.blockPos.z = param.body.opendialogueinfo.z or 0
    self.ctrl.t_InteractListData = {}
    self.ctrl.t_CurInteractData = {}
    self.ctrl.t_NpcDialogueFunction = {}
    self.ctrl:InitView()
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function npcDialogueFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function npcDialogueFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function npcDialogueFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function npcDialogueFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("npcDialogueFrameAutoGen")
  end)
  for i = 1, 4 do
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_right[i], UIEventType_Click, function(obj, context)
      local index = obj:getCustomData() or nil
      if not index then
        return
      end
      self:AnswerBtnClick(index)
    end)
  end
end

function npcDialogueFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_right = {}
  local rightFrame = self.root:getChild("right_frame")
  for i = 1, 4 do
    self.widgets.btn_right[i] = rightFrame:getChild("btn_right_0" .. i)
    self.widgets.btn_right[i]:setCustomData(i)
  end
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.bkg_small_right = rightFrame:getChild("bkg_small_right")
  self.widgets.title_up = self.root:getChild("title_up")
  self.widgets.title_down = self.root:getChild("title_down")
end
