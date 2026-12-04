local VipPreviewFromView = Class("VipPreviewFromView", ClassList.UIBaseView)

function VipPreviewFromView:Create(param)
  return ClassList.VipPreviewFromView.new(param)
end

function VipPreviewFromView:Init(param)
  self.super:Init(param)
end

function VipPreviewFromView:InitView()
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.root:addRelation(scence, Size_RelationType)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(1013)
  self.widgets.Fromctrl = self.root:getChildByPath("n1.n1"):getController("c1")
  self.widgets.CustNum = self.widgets.buybtton:getChild("Custnum")
end

function VipPreviewFromView:GetTexts()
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

function VipPreviewFromView:SetParam(Param, authorid, cust)
  self:SetAuthorinfo(authorid)
  self.widgets.CustNum:setText(tostring(cust))
  if next(Param) ~= nil then
    local isableshow = true
    if isableshow then
      local filterStr = DefMgr:filterString(Param.desc, true)
      if filterStr ~= Param.desc or FilterMgr.GetFilterScore(Param.desc) then
        self.widgets.desc:setText(filterStr)
      else
        self.widgets.desc:setText(Param.desc)
      end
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
          local filterStr = DefMgr:filterString(showtext, true)
          if filterStr ~= showtext or FilterMgr.GetFilterScore(showtext) then
            texts[k]:setText(filterStr)
          else
            texts[k]:setText(showtext)
          end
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

function VipPreviewFromView:SetAuthorinfo(uin)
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
