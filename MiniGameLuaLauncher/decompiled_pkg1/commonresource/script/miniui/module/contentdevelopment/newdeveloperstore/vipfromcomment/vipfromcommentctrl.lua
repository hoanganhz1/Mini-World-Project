local VipFromCommentCtrl = Class("VipFromCommentCtrl", ClassList.UIBaseCtrl)

function VipFromCommentCtrl:Create(param)
  return ClassList.VipFromCommentCtrl.new(param)
end

function VipFromCommentCtrl:Init(param)
  self.super:Init(param)
end

function VipFromCommentCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegEvent()
  self.view:SetParam(self.model:GetVipInfo())
end

function VipFromCommentCtrl:Refresh()
  self.super:Refresh()
end

function VipFromCommentCtrl:Reset()
  self.super:Reset()
end

function VipFromCommentCtrl:Remove()
  self.super:Reset()
  self:RmoveEvent()
end

function VipFromCommentCtrl:RegEvent()
  self.vipsetchangeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "VIPSET_CHANGE", function(context)
    local paramData = context:GetParamData()
    local strdata = paramData.data
    local ret, data = pcall(JSON.decode, JSON, strdata)
    local vipinfo = self.model:GetVipInfo()
    vipinfo = vipinfo.Vipinfo
    if ret and data.changetype and data.changetype == 4 then
      if vipinfo.updown == 1 then
        GetInst("NewDeveloperStoreInterface"):VipSetReport("VIPManageON", "click")
      elseif vipinfo.updown == 2 then
        GetInst("NewDeveloperStoreInterface"):VipSetReport("VIPManageOFF", "click")
      end
    end
    if self.model:GetIsUpLoad() and ret then
      if data.changetype == 4 then
        GetInst("NewDeveloperStoreServer"):SetOpenVipInfo(self.model:GetMapid(), vipinfo.updown, function(code, msg)
          if code == 0 then
          end
        end)
      else
        if data.changetype == 2 then
          GetInst("NewDeveloperStoreServer"):DelVipInfo(self.model:GetMapid(), function(code, msg)
            if code == 0 then
            end
          end)
        else
        end
      end
    end
    self.view:SetParam(self.model:GetVipInfo())
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.vipitemUpload, UIEventType_Click, function(obj, context)
    if self.VipitemUploadClick then
      self:VipitemUploadClick(obj, context)
    end
  end)
end

function VipFromCommentCtrl:RmoveEvent()
  if self.vipsetchangeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "VIPSET_CHANGE", self.vipsetchangeCall)
  end
end

function VipFromCommentCtrl:FGUIHandleEvent(eventName)
end

function VipFromCommentCtrl:ViptabClick(obj, context)
end

function VipFromCommentCtrl:VipitemUploadClick(obj, context)
  self.UploadClick = true
  context:preventDefault()
  local vipinfo = self.model:GetVipInfo().Vipinfo
  if vipinfo.state and vipinfo.state == 1 then
    return
  end
  if vipinfo.updown == 1 then
    MessageBox(28, GetS(23152), function(btn)
      if btn == "left" then
        vipinfo.updown = 2
        local param = {}
        param.Vipinfo = {}
        param.Vipinfo = vipinfo
        local changedate = {}
        changedate.changetype = 4
        changedate.comment = param
        local ret, senddata = pcall(JSON.encode, JSON, changedate)
        if ret then
          SandboxLua.eventDispatcher:Emit(nil, "VIPSET_CHANGE", MNSandbox.SandboxContext():SetData_String("data", senddata))
        end
      elseif btn == "right" then
      end
    end)
  else
    if vipinfo.updown == 1 then
      vipinfo.updown = 2
    else
      vipinfo.updown = 1
    end
    local param = {}
    param.Vipinfo = {}
    param.Vipinfo = vipinfo
    local changedate = {}
    changedate.changetype = 4
    changedate.comment = param
    local ret, senddata = pcall(JSON.encode, JSON, changedate)
    if ret then
      SandboxLua.eventDispatcher:Emit(nil, "VIPSET_CHANGE", MNSandbox.SandboxContext():SetData_String("data", senddata))
    end
  end
end

function VipFromCommentCtrl:AddButtonClick(obj, context)
  local para = {
    fullScreen = {Type = "Normal"},
    vipinfo = self.model:GetVipInfo(),
    isUpload = self.model:GetIsUpLoad(),
    Storetype = self.model:GetStoreType(),
    mapid = self.model:GetMapid(),
    authorUin = self.model:GetAuthorUin()
  }
  GetInst("MiniUIManager"):OpenUI("VipSet", "miniui/miniworld/NewDeveloperStore", "VipSetAutoGen", para)
end

function VipFromCommentCtrl:VipitemClick(obj, context)
  if self.UploadClick then
    self.UploadClick = false
  else
    local vipinfo = self.model:GetVipInfo().Vipinfo
    if vipinfo.state and vipinfo.state == 1 then
      return
    end
    local para = {
      fullScreen = {Type = "Normal"},
      vipinfo = self.model:GetVipInfo(),
      isUpload = self.model:GetIsUpLoad(),
      Storetype = self.model:GetStoreType(),
      mapid = self.model:GetMapid(),
      authorUin = self.model:GetAuthorUin()
    }
    GetInst("MiniUIManager"):OpenUI("VipSet", "miniui/miniworld/NewDeveloperStore", "VipSetAutoGen", para)
  end
end
