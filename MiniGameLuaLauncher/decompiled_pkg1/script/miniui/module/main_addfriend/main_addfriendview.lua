local main_addfriendView = Class("main_addfriendView", ClassList.UIBaseView)

function main_addfriendView:Create(param)
  return ClassList.main_addfriendView.new(param)
end

function main_addfriendView:Init(param)
  self.super:Init(param)
end

function main_addfriendView:InitView()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(1000)
  self.root:setClickPass(true)
  self.askaddfriendText = self.root:getChild("r_title_invite")
  self.noshowText = self.root:getChild("r_title_noshow")
  self.btnagreeText = self.widgets.btn_agree:getChild("title")
  self.btnignoreText = self.widgets.btn_ignore:getChild("title")
  self.noshowText:setText(GetS(190010))
  self.btnagreeText:setText(GetS(190005))
  self.btnignoreText:setText(GetS(190006))
end

function main_addfriendView:GetbtnignoreText()
  return self.btnignoreText
end

function main_addfriendView:GetCheckState()
  return self.widgets.btn_check:isSelected()
end

function main_addfriendView:SetCheckState(val)
  self.widgets.btn_check:setSelected(val)
end

function main_addfriendView:ShowIgnoreText(time)
  self.btnignoreText:setText(GetS(190006, time))
end

function main_addfriendView:ShowAskaddfriendText(name, uin)
  print("ShowAskaddfriendText name,uin=", name, uin)
  AreaFlagMgr:GetChatAreaFlagName(uin, function(imgName)
    print("ShowAskaddfriendText imgName=", imgName)
    if imgName ~= "" then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/login"
      })
      local nameStr = GetS(190007, name)
      local flagDiv = string.format("<img src='ui://login/image/area/%s'>", imgName)
      local showStr = GenerateUBBStr(nameStr)
      local strs = string.split(showStr, "[/color]")
      local showFlagStr = GenerateUBBStr(nameStr)
      print("ShowAskaddfriendText strs=", strs)
      if strs and strs[2] then
        showFlagStr = string.format("%s%s%s%s", strs[1], "[/color]", flagDiv, strs[2])
      end
      self.askaddfriendText:setText(showFlagStr)
    else
      self.askaddfriendText:setText(GenerateUBBStr(GetS(190007, name)))
    end
  end)
end
