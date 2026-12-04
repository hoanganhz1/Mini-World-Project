local VIPCommentCommentView = Class("VIPCommentCommentView", ClassList.UIBaseView)

function VIPCommentCommentView:Create(param)
  return ClassList.VIPCommentCommentView.new(param)
end

function VIPCommentCommentView:Init(param)
  self.super:Init(param)
end

function VIPCommentCommentView:InitView()
  self.widgets.Fromctrl = self.root:getChild("n0"):getController("c1")
  self.widgets.CustNum = self.widgets.buybtton:getChildByPath("Custnum")
end

function VIPCommentCommentView:GetTexts()
  local texts = {
    self.widgets.vip1,
    self.widgets.vip2,
    self.widgets.vip3,
    self.widgets.local1vip1,
    self.widgets.local1vip2,
    self.widgets.local1vip3,
    self.widgets.local3vip1,
    self.widgets.local3vip2,
    self.widgets.local3vip3
  }
  return texts
end

function VIPCommentCommentView:SetParam(Param, authorid, cust, upload)
  self:SetAuthorinfo(authorid)
  self.widgets.CustNum:setText(tostring(cust))
  if next(Param) ~= nil and Param.updown == 1 then
    local isableshow = false
    if Param.state then
      if Param.state == 2 then
        isableshow = true
      end
    elseif upload then
      isableshow = false
    else
      isableshow = true
    end
    if isableshow then
      self.widgets.desc:setText(Param.desc)
      local info = GetInst("NewDeveloperStoreInterface"):DealVipSetInfoString(Param.info)
      local texts = self:GetTexts()
      local index = 1
      local showtext = ""
      local Currentline = 1
      local NUllCount = 0
      local NUllLines = {}
      for k, v in pairs(info) do
        if v ~= "" then
          showtext = index .. "." .. v
          texts[k]:setText(showtext)
        else
          texts[k]:setText("")
          NUllCount = NUllCount + 1
        end
        index = index + 1
        if index == 4 then
          index = 1
          if NUllCount == 3 then
            table.insert(NUllLines, Currentline)
          end
          NUllCount = 0
          Currentline = Currentline + 1
        end
      end
      if #NUllLines == 3 then
      elseif #NUllLines == 2 then
        self.widgets.Fromctrl:setSelectedIndex(0)
      elseif #NUllLines == 1 then
        self.widgets.Fromctrl:setSelectedIndex(1)
      else
        self.widgets.Fromctrl:setSelectedIndex(2)
      end
    end
  else
  end
end

function VIPCommentCommentView:stringsplit(str, input, delimiter)
  input = tostring(input)
  delimiter = tostring(delimiter)
  if delimiter == "" then
    return false
  end
  local pos, arr = 0, {}
  for st, sp in function()
    return string.find(str, input, delimiter, pos, true)
  end, nil, nil do
    table.insert(arr, string.sub(input, pos, st - 1))
    pos = sp + 1
  end
  table.insert(arr, string.sub(input, pos))
  return arr
end

function VIPCommentCommentView:SetAuthorinfo(uin)
  local function callBack(ret)
    if ret and ret.ret then
      if ret.ret == 1 then
        return
      elseif ret.ret == 404 then
      end
      
      local function pcallFunction()
        t_exhibition.setRetToPoolByUin(ret, uin)
        local profile = ret.profile
        if profile then
          local playerInfo = {}
          if profile.RoleInfo then
            playerInfo.NickName = profile.RoleInfo.NickName or ""
            playerInfo.SkinID = profile.RoleInfo.SkinID or 0
            playerInfo.Model = profile.RoleInfo.Model or 0
            if 0 >= playerInfo.Model then
              playerInfo.Model = 2
            end
          end
          self.widgets.authorName:setText(GenerateUBBStr(DefMgr:filterString(playerInfo.NickName)))
          HeadCtrl:SetPlayerHeadIcoByUin(self.widgets.ico, uin, playerInfo.Model, playerInfo.SkinID)
          local author_frame_id = profile.head_frame_id or 1
          setUIObjectHeadPic(self.widgets.icoFrame, author_frame_id)
        end
      end
      
      pcall(pcallFunction)
    end
  end
  
  t_exhibition:GetPlayerProfileByUin(uin, callBack, nil)
end
