local VipSetCtrl = Class("VipSetCtrl", ClassList.UIBaseCtrl)

function VipSetCtrl:Create(param)
  return ClassList.VipSetCtrl.new(param)
end

function VipSetCtrl:Init(param)
  self.super:Init(param)
end

function VipSetCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegEvent()
  self.view:SetParam(self.model:GetVipInfo())
  GetInst("NewDeveloperStoreInterface"):VipSetReport("-", "view")
end

function VipSetCtrl:Refresh()
  self.super:Refresh()
end

function VipSetCtrl:RegEvent()
  self:InputRegEvent(self.view:GetInfoDesc(), 50)
  local inpus = self.view:GetInfoEds()
  for k, v in pairs(inpus) do
    self:InputRegEvent(v, 8)
  end
end

function VipSetCtrl:InputRegEvent(input, maxNum)
  local editinput = input:getChild("m1_input")
  local editinputCtr = input:getController("c1")
  GetInst("MiniUIEventDispatcher"):addEventListener(editinput, UIEventType_GainFocus, function(obj, context)
    editinputCtr:setSelectedIndex(1)
    self.shouldReport = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(editinput, UIEventType_LostFocus, function(obj, context)
    local text = editinput:getText()
    text = self:FormatStr(text)
    editinput:setText(text)
    if text ~= "" then
    else
      editinputCtr:setSelectedIndex(0)
    end
    self.view:CheckInput()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(editinput, UIEventType_TextChange, function(obj, context)
    local text = editinput:getText()
    local stText = string_trim(text)
    if stText ~= "" then
      editinputCtr:setSelectedIndex(1)
    end
    if #stText > maxNum then
      local stlen, stnum, sthNum = GetInst("CommentSystemInterface"):utf8len(stText)
      if stlen > maxNum then
        stText = GetInst("CommentSystemInterface"):EditSubString(stText, maxNum)
        editinput:setText(stText)
      end
    end
  end)
end

function VipSetCtrl:Reset()
  self.super:Reset()
end

function VipSetCtrl:Remove()
  self.super:Reset()
end

function VipSetCtrl:FGUIHandleEvent(eventName)
end

function VipSetCtrl:CloseClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("VipSetAutoGen")
end

function VipSetCtrl:FormatStr(text)
  local text = string.gsub(text, "%s+", "")
  text = string.gsub(text, "%p+", "")
  return text
end

function VipSetCtrl:N1PreviewClick(obj, context)
  local viewinfo = self.view:GetInfos()
  local viewdesc = self.view:GetDesc()
  local viewUp = self.view:GetUploadStyle()
  local param = {}
  param.Vipinfo = {}
  param.Vipinfo.info = viewinfo
  param.Vipinfo.desc = viewdesc
  param.Vipinfo.updown = viewUp
  param.Storetype = self.model:GetStoreType()
  param.authorUin = self.model:GetAuthorUin()
  param.mapid = self.model:GetMapid()
  param.isUpload = self.model:GetIsUpLoad()
  param.fullScreen = {Type = "Normal"}
  GetInst("MiniUIManager"):OpenUI("VipPreviewFrom", "miniui/miniworld/NewDeveloperStore", "VipPreviewFromAutoGen", param)
end

function VipSetCtrl:SwitchClick(obj, context)
  if not self.view.widgets.switch:isSelected() and self.model:GetIsUpLoad() then
    do
      local param = self.model:GetVipInfo()
      if param.Vipinfo and param.Vipinfo.updown == 1 then
        MessageBox(28, GetS(23152), function(btn)
          if btn == "left" then
          elseif btn == "right" then
            self.view.widgets.switch:setSelected(true)
          end
        end)
      else
      end
    end
  else
  end
end

function VipSetCtrl:N1SubmitClick(obj, context)
  local viewinfo = self.view:GetInfos()
  local viewdesc = self.view:GetDesc()
  local viewUp = self.view:GetUploadStyle()
  local param = self.model:GetVipInfo()
  local datachange, oncestatuschang = self:CheckIsChange(viewinfo, viewdesc, viewUp, param.Vipinfo)
  local stype = self.view:GetSetType()
  local view_filterStr = DefMgr:filterString(viewinfo, true)
  if view_filterStr ~= viewinfo or FilterMgr.GetFilterScore(viewinfo) then
    ShowGameTipsWithoutFilter(GetS(9200100), 3)
    return
  end
  local desc_filterStr = DefMgr:filterString(viewdesc, true)
  if desc_filterStr ~= viewdesc or FilterMgr.GetFilterScore(viewdesc) then
    ShowGameTipsWithoutFilter(GetS(9200100), 3)
    return
  end
  GetInst("NewDeveloperStoreInterface"):VipSetReport("VIPManage", "click", stype)
  if datachange then
    param.Vipinfo.info = viewinfo
    param.Vipinfo.desc = viewdesc
    param.Vipinfo.updown = viewUp
    local changedate = {}
    if oncestatuschang then
      changedate.changetype = 4
    else
      changedate.changetype = 3
    end
    changedate.comment = param
    local ret, senddata = pcall(JSON.encode, JSON, changedate)
    if ret then
      SandboxLua.eventDispatcher:Emit(nil, "VIPSET_CHANGE", MNSandbox.SandboxContext():SetData_String("data", senddata))
    end
  end
  self:CloseClick()
end

function VipSetCtrl:N1N14Click(obj, context)
  MessageBox(28, GetS(23151), function(btn)
    if btn == "left" then
      local param = self.model:GetVipInfo()
      param.Vipinfo = {}
      local changedate = {}
      changedate.changetype = 2
      changedate.comment = param
      local ret, senddata = pcall(JSON.encode, JSON, changedate)
      if ret then
        SandboxLua.eventDispatcher:Emit(nil, "VIPSET_CHANGE", MNSandbox.SandboxContext():SetData_String("data", senddata))
      end
      self:CloseClick()
    elseif btn == "right" then
    end
  end)
end

function VipSetCtrl:CheckIsChange(info, desc, upload, param)
  local change = false
  local uploadchange = false
  if param and param.info and param.desc and param.updown then
    if param.info ~= info or param.desc ~= desc or param.updown ~= upload then
      change = true
      if param.updown ~= upload and param.info == info and param.desc == desc then
        uploadchange = true
      end
    end
  else
    change = true
  end
  return change, uploadchange
end
