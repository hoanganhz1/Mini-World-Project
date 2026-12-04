local BlockSetGravityCtrl = Class("BlockSetGravityCtrl", ClassList.UIBaseCtrl)

function BlockSetGravityCtrl:Create(param)
  return ClassList.BlockSetGravityCtrl.new(param)
end

function BlockSetGravityCtrl:Init(param)
end

function BlockSetGravityCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
end

function BlockSetGravityCtrl:Refresh()
  if CurWorld then
    local curOpId = 0
    local val = 0
    curOpId, val = CurWorld:getRuleOptionID(GMRULE_GRAVITYFACTOR, curOpId, val)
    getglobal("BlockSetGravitySliderBar"):SetValue(val)
  end
end

function BlockSetGravityCtrl:CloseBtnClicked()
  self:Close()
end

function BlockSetGravityCtrl:Close()
  GetInst("UIManager"):Close("BlockSetGravity")
end

function BlockSetGravityCtrl:Confirm()
  if CurWorld ~= nil then
    local curValue = getglobal("BlockSetGravitySliderBar"):GetValue()
    CurWorld:setGameRule(GMRULE_GRAVITYFACTOR, 8, curValue)
  end
  self:Close()
end

function BlockSetGravityCtrl:SliderValueChanged()
  local curValue = this:GetValue()
  local minValue = 0.1
  local maxValue = 10
  local valueStep = 0.1
  local ratio = (curValue - minValue) / (maxValue - minValue)
  local width = 338
  local progress = width * ratio
  local val = self.view:GetChild("RightTxt", this)
  local pro = self.view:GetChild("Bkg1", this)
  val:SetText(tonumber(string.format("%0.1f", curValue)))
  pro:ChangeTexUVWidth(progress)
  pro:SetWidth(progress)
end

function BlockSetGravityCtrl:SliderLeftRightBtnClicked(isRight)
  local parentName = this:GetParentFrame():GetName()
  local bar = getglobal(parentName .. "Bar")
  local curValue = bar:GetValue()
  local minValue = 0.1
  local maxValue = 10
  local valueStep = 0.1
  if isRight then
    curValue = curValue + valueStep
    if maxValue < curValue then
      return
    end
  else
    curValue = curValue - valueStep
    if minValue > curValue then
      return
    end
  end
  bar:SetValue(curValue)
end
