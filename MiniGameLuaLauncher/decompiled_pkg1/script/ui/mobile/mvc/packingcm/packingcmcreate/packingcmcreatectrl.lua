local PackingCMCreateCtrl = Class("PackingCMCreateCtrl", ClassList.UIBaseCtrl)

function PackingCMCreateCtrl:Create(param)
  print("PackingCMCreateCtrl:Create:")
  return ClassList.PackingCMCreateCtrl.new(param)
end

function PackingCMCreateCtrl:Init(param)
  print("PackingCMCreateCtrl:Init:")
  self.define.CREATE_TIME_OUT = 10
end

function PackingCMCreateCtrl:Start()
  getglobal("PackingCMCreate"):setUpdateTime(1)
end

function PackingCMCreateCtrl:Reset()
  self.view:Reset()
end

function PackingCMCreateCtrl:Refresh()
  print("PackingCMCreateCtrl:Refresh():")
  self.model:InitData()
end

function PackingCMCreateCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function PackingCMCreateCtrl:OkBtnClicked()
  local nameString = self.view:GetName()
  if CheckFilterString(nameString) then
    self.view:SetName("")
    ShowGameTips(GetS(121), 3)
    return
  end
  local descString = self.view:GetDesc()
  if CheckFilterString(descString) then
    self.view:SetDesc("")
    ShowGameTips(GetS(121), 3)
    return
  end
  local data
  if self.model:GetIncomingParam() then
    data = self.model:GetIncomingParam()
  end
  data = data or {
    x = 0,
    y = 0,
    z = 0,
    rotateType = 0
  }
  if CustomModelPacking:isSecondaryCreation() then
    MessageBox(5, GetS(16130), function(btn)
      if btn == "left" then
        CustomModelPacking:requestCreatePackingFcm(nameString, descString, data.x, data.y, data.z, data.rotateType)
        ShowLoadLoopFrame3(true, "file:PackingCMCreateCtrl -- func:OkBtnClicked 1")
        self.model:SetCreateTime(0)
      elseif btn == "right" then
      end
    end)
  else
    CustomModelPacking:requestCreatePackingFcm(nameString, descString, data.x, data.y, data.z, data.rotateType)
    ShowLoadLoopFrame3(true, "file:PackingCMCreateCtrl -- func:OkBtnClicked 2")
    self.model:SetCreateTime(0)
  end
end

function PackingCMCreateCtrl:CreatePackingCMResultHandle(result)
  ShowLoadLoopFrame3(false)
  if result == 1 then
    self:CloseBtnClicked()
    local mode = 1
    if GetInst("UIManager"):GetCtrl("PackingCM") then
      mode = GetInst("UIManager"):GetCtrl("PackingCM").model:GetPackingMode()
    end
    local gameType = AccountManager:getMultiPlayer() > 0 and "multi" or "single"
    statisticsGameEventNew(30200, mode, gameType)
    if GetInst("UIManager"):GetCtrl("PackingCMAjust") then
      GetInst("UIManager"):GetCtrl("PackingCMAjust"):CloseBtnClicked()
    end
  else
    ShowGameTips("createPackingCM fail (" .. result .. ")")
  end
end

function PackingCMCreateCtrl:OnUpdate()
  print("kekeke  PackingCMCreateCtrl OnUpdate")
  local createTime = self.model:GetCreateTime()
  if 0 <= createTime then
    createTime = createTime + 1
    if createTime >= self.define.CREATE_TIME_OUT then
      ShowLoadLoopFrame3(false)
      ShowGameTips(GetS(16022))
      self.model:SetCreateTime(-1)
    else
      self.model:SetCreateTime(createTime)
    end
  end
end

function PackingCMCreateCtrl:NameEditOnEnterPressed()
end

function PackingCMCreateCtrl:DescEditOnEnterPressed()
end
