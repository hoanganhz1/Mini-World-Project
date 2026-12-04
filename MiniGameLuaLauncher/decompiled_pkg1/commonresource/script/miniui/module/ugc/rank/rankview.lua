local RankView = Class("RankView", ClassList.UIBaseView)

function RankView:Create(param)
  return ClassList.RankView.new(param)
end

function RankView:Init(param)
  self.super:Init(param)
  if GetClientInfo():isPC() then
    self.root:setPosition(20, 144)
  else
    self.root:setPosition(40, 144)
  end
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(10)
end

local iconPath = "ui://ugc_common/icon/icon_rank_"

function RankView:InitView()
  self.rankPanel = self.root:getChild("rankPanel")
  self.rankPanel:setVisible(false)
  self.btnBlack = self.rankPanel:getChild("btnBlack")
  self.ranktab = self.rankPanel:getChild("ranktab")
  self.list = self.rankPanel:getChild("list")
  self.emptyBg = self.rankPanel:getChild("emptyBg")
  self.tips = self.rankPanel:getChild("tips")
  self.loadbg = self.rankPanel:getChild("loadbg")
  self.emptyBg:setVisible(false)
  self.tips:setVisible(false)
  self.list:setVirtual()
  self.myNum = self.rankPanel:getChild("myNum")
  self.myName = self.rankPanel:getChild("myName")
  self.myData = self.rankPanel:getChild("myData")
  self.myIcon = self.rankPanel:getChild("myIcon")
  self.selfInfo = self.rankPanel:getChild("selfInfo")
  self.bomBg = self.rankPanel:getChild("bomBg")
  self.topBg = self.rankPanel:getChild("topBg")
  if CurMainPlayer ~= nil then
    self.uin = CurMainPlayer:getUin()
  end
  GetInst("MiniUIComponents"):setCallback(self.ranktab, "GList.itemRenderer", function(comp, idx, obj)
    self:OnRankTabRenderer(comp, idx, obj)
  end)
  GetInst("MiniUIComponents"):setCallback(self.list, "GList.itemRenderer", function(comp, idx, obj)
    self:OnItemRenderer(comp, idx, obj)
  end)
  GetInst("MiniUIComponents"):setCallback(self.list, "GList.itemProvider", function(comp, idx)
    return self:OnItemProvider(comp, idx)
  end)
  self:InitMainBtn()
end

function RankView:InitMainBtn()
  self.showRanBtn = self.root:getChild("showicon")
  self.showRanBtn:setPosition(0, 0)
end

function RankView:OnRankTabRenderer(comp, idx, obj)
  local btn = tolua.cast(obj, "miniui.GButton")
  local name = btn:getChild("name")
  if self.tabData and self.tabData[idx + 1] then
    name:setText(self.tabData[idx + 1])
  end
  obj:setCustomData(idx + 1)
  self:SetTab(btn, self.tabSelectIndex == idx + 1)
  if self.tabSelectIndex == idx + 1 then
    self.tabSelectNode = btn
  end
end

function RankView:SetTab(tabNode, isSelect)
  if tolua.isnull(tabNode) then
    return
  end
  local name = tabNode:getChild("name")
  local line = tabNode:getChild("lineIcon")
  if isSelect then
    name:setAlpha(1)
  else
    name:setAlpha(0.8)
  end
  line:setVisible(isSelect)
end

function RankView:OnItemProvider(comp, idx)
  if self.rankData.cfg.classify == MapRankClassify.Player then
    if self.rankData.cfg.sorttype == MakRankSortType.List then
      return "ui://ugc_rank/rankItem"
    else
      return "ui://ugc_rank/rankItemNum"
    end
  elseif self.rankData.cfg.classify == MapRankClassify.Team then
    return "ui://ugc_rank/rankTeamItem"
  else
    local menuIndex, itemIndex = self:ChangeToDataIndex(idx)
    if menuIndex ~= nil then
      if itemIndex == 0 then
        return "ui://ugc_rank/rankTeamItem"
      elseif self.rankData.cfg.sorttype == MakRankSortType.List then
        return "ui://ugc_rank/rankItem"
      else
        return "ui://ugc_rank/rankItemNum"
      end
    end
  end
  return "ui://ugc_rank/rankItemNum"
end

local teamColor = {
  {
    bg = {
      r = 104,
      g = 56,
      b = 41
    },
    bg2 = {
      r = 252,
      g = 93,
      b = 71
    },
    font = {
      r = 255,
      g = 135,
      b = 119
    }
  },
  {
    bg = {
      r = 27,
      g = 60,
      b = 109
    },
    bg2 = {
      r = 29,
      g = 160,
      b = 255
    },
    font = {
      r = 122,
      g = 223,
      b = 255
    }
  },
  {
    bg = {
      r = 25,
      g = 106,
      b = 38
    },
    bg2 = {
      r = 63,
      g = 252,
      b = 31
    },
    font = {
      r = 130,
      g = 255,
      b = 109
    }
  },
  {
    bg = {
      r = 74,
      g = 59,
      b = 106
    },
    bg2 = {
      r = 210,
      g = 29,
      b = 255
    },
    font = {
      r = 242,
      g = 158,
      b = 255
    }
  },
  {
    bg = {
      r = 104,
      g = 96,
      b = 18
    },
    bg2 = {
      r = 255,
      g = 245,
      b = 0
    },
    font = {
      r = 255,
      g = 242,
      b = 128
    }
  },
  {
    bg = {
      r = 107,
      g = 69,
      b = 24
    },
    bg2 = {
      r = 255,
      g = 167,
      b = 34
    },
    font = {
      r = 255,
      g = 194,
      b = 74
    }
  }
}

function RankView:ChangeToDataIndex(index)
  local data = self.rankData.data
  if data and index ~= nil and 0 <= index and 0 < #data then
    local n = 0
    local m = 0
    for i = 1, #data do
      if data[i].players then
        m = #data[i].players
      else
        m = 0
      end
      if index < n + 1 + m then
        return i, index - n
      else
        n = n + 1 + m
      end
    end
    if data[#data].players then
      return nil, #data[#data].players, n
    end
  end
end

local lvColor = {
  {
    r = 255,
    g = 229,
    b = 0
  },
  {
    r = 200,
    g = 242,
    b = 255
  },
  {
    r = 230,
    g = 182,
    b = 112
  }
}

function RankView:OnItemRenderer(comp, idx, obj)
  if self.rankData then
    local btn = tolua.cast(obj, "miniui.GButton")
    local bg = btn:getChild("bg")
    local name = btn:getChild("name")
    local data = btn:getChild("data")
    local icon = btn:getChild("icon")
    local num = btn:getChild("num")
    local iconix = self.rankData.cfg.iconix
    btn:setCustomData(nil)
    if self.rankData.cfg.classify == MapRankClassify.Team then
      local teamBg = btn:getChild("teamBg")
      local bgb = btn:getChild("bgb")
      local d = self.rankData.data[idx + 1]
      if d then
        bg:setVisible(true)
        if d.id == 0 then
          bgb:setAlpha(0.4)
          teamBg:setVisible(false)
          bg:setVisible(false)
        else
          bgb:setAlpha(0.3)
          teamBg:setVisible(true)
          bg:setVisible(true)
          if d.id and teamColor[d.id] then
            teamBg:setColor(teamColor[d.id].bg2)
            bg:setColor(teamColor[d.id].bg)
            icon:setColor(teamColor[d.id].font)
            data:setColor(teamColor[d.id].font)
          end
        end
        name:setVisible(true)
        data:setVisible(true)
        icon:setVisible(iconix ~= 0)
        if iconix ~= 0 then
          icon:setIcon(iconPath .. iconix - 1)
        end
        if d.id and teamColor[d.id] then
          teamBg:setColor(teamColor[d.id].bg2)
          bg:setColor(teamColor[d.id].bg)
          icon:setColor(teamColor[d.id].font)
          data:setColor(teamColor[d.id].font)
        end
        if num then
          num:setText(idx + 1)
        end
        name:setText(d.name)
        data:setText(self:ChangeValue(d.value))
        if self.rankData.cfg.sorttype == MakRankSortType.List then
          name:setPosition(16, 8)
          if num then
            num:setVisible(false)
          end
        else
          name:setPosition(40, 8)
          if num then
            num:setVisible(true)
          end
        end
      else
        if num then
          num:setVisible(false)
        end
        teamBg:setVisible(false)
        name:setVisible(false)
        data:setVisible(false)
        icon:setVisible(false)
        bg:setVisible(false)
        if idx % 2 == 0 then
          bgb:setAlpha(0.4)
        else
          bgb:setAlpha(0.3)
        end
      end
    elseif self.rankData.cfg.classify == MapRankClassify.Player then
      local d = self.rankData.data[idx + 1]
      if d then
        btn:setCustomData(d)
        if num then
          num:setText(idx + 1)
          name:setPosition(48, 8)
          num:setPosition(22, 8)
        else
          name:setPosition(16, 8)
        end
        name:setText(d.name)
        data:setText(self:ChangeValue(d.value))
        if num then
          num:setVisible(true)
        end
        name:setVisible(true)
        data:setVisible(true)
        icon:setVisible(iconix ~= 0)
        if iconix ~= 0 then
          icon:setIcon(iconPath .. iconix - 1)
        end
        local color = {
          r = 255,
          g = 255,
          b = 255
        }
        if idx < 3 then
          color = lvColor[idx + 1]
        end
        name:setColor(color)
        icon:setColor(color)
        if num then
          num:setColor(color)
        end
        data:setColor(color)
      else
        if num then
          num:setVisible(false)
        end
        name:setVisible(false)
        data:setVisible(false)
        icon:setVisible(false)
      end
      bg:setColor({
        r = 0,
        g = 0,
        b = 0
      })
      if idx % 2 == 0 then
        bg:setAlpha(0.4)
      else
        bg:setAlpha(0.3)
      end
    else
      local menuIndex, itemIndex, allNum = self:ChangeToDataIndex(idx)
      if menuIndex == nil then
        if num then
          num:setVisible(false)
        end
        name:setVisible(false)
        data:setVisible(false)
        icon:setVisible(false)
        itemIndex = itemIndex or 0
        local flag = idx
        if itemIndex % 2 == allNum % 2 then
          flag = idx + 1
        end
        if flag % 2 == 0 then
          bg:setAlpha(0.4)
        else
          bg:setAlpha(0.3)
        end
      elseif itemIndex == 0 then
        local d = self.rankData.data[menuIndex]
        if d then
          local teamBg = btn:getChild("teamBg")
          local bgb = btn:getChild("bgb")
          if d.id == 0 then
            bgb:setAlpha(0.4)
            teamBg:setVisible(false)
            bg:setVisible(false)
          else
            bgb:setAlpha(0.3)
            teamBg:setVisible(true)
            bg:setVisible(true)
            if d.id and teamColor[d.id] then
              teamBg:setColor(teamColor[d.id].bg2)
              bg:setColor(teamColor[d.id].bg)
              icon:setColor(teamColor[d.id].font)
              data:setColor(teamColor[d.id].font)
            end
          end
          if num then
            num:setVisible(false)
          end
          name:setVisible(true)
          data:setVisible(true)
          icon:setVisible(iconix ~= 0)
          if iconix ~= 0 then
            icon:setIcon(iconPath .. iconix - 1)
          end
          name:setText(d.name)
          data:setText(self:ChangeValue(d.value))
          name:setPosition(16, 8)
        end
      elseif self.rankData.data[menuIndex] and self.rankData.data[menuIndex].players then
        local d = self.rankData.data[menuIndex].players[itemIndex]
        if d then
          btn:setCustomData(d)
          if num then
            num:setText(itemIndex)
            name:setPosition(66, 8)
            num:setPosition(40, 8)
          else
            name:setPosition(34, 8)
          end
          name:setText(d.name)
          data:setText(self:ChangeValue(d.value))
          bg:setColor({
            r = 0,
            g = 0,
            b = 0
          })
          local color = {
            r = 255,
            g = 255,
            b = 255
          }
          name:setColor(color)
          icon:setColor(color)
          if num then
            num:setColor(color)
          end
          data:setColor(color)
          if itemIndex % 2 == 0 then
            bg:setAlpha(0.4)
          else
            bg:setAlpha(0.3)
          end
          if num then
            num:setVisible(true)
          end
          name:setVisible(true)
          data:setVisible(true)
          icon:setVisible(false)
        end
      end
    end
  end
end

function RankView:RefreshRankTab(data, defaultSelectIndex)
  self.tabData = data
  self.tabSelectIndex = defaultSelectIndex or 1
  self.ranktab:setNumItems(#data)
end

function RankView:SetTabSelect(tab)
  if self.tabSelectNode and self.tabSelectNode ~= tab then
    self:SetTab(self.tabSelectNode, false)
  end
  self:SetTab(tab, true)
  self.tabSelectNode = tab
end

function RankView:SetSelfInfo(data)
  if data then
    if self.rankData.cfg.sorttype == MakRankSortType.List then
      self.myNum:setVisible(false)
      self.myName:setX(16)
    else
      self.myNum:setVisible(true)
      self.myName:setX(48)
      if data.index then
        self.myNum:setText(data.index)
      else
        self.myNum:setText("--")
      end
    end
    self.myName:setText(data.name)
    self.myData:setText(self:ChangeValue(data.value))
    self.myIcon:setVisible(self.rankData.cfg.iconix ~= 0)
    if self.rankData.cfg.iconix ~= 0 then
      self.myIcon:setIcon(iconPath .. self.rankData.cfg.iconix - 1)
    end
  end
end

function RankView:RefreshRankList(data, isScrollTop)
  if data then
    self.rankData = data
    if data.cfg.classify == MapRankClassify.Team then
      self.list:setSize(320, 192)
    else
      self.list:setSize(320, 176)
    end
    if data.cfg.classify == MapRankClassify.Player and data.cfg.showself == 1 then
      self.selfInfo:setVisible(true)
      self.bomBg:setSize(320, 32)
    else
      self.selfInfo:setVisible(false)
      self.bomBg:setSize(320, 16)
    end
    local size = 0
    if data.data then
      size = #data.data
      if data.cfg.classify == MapRankClassify.All then
        for i = 1, #data.data do
          if data.data[i].players then
            size = size + #data.data[i].players
          end
        end
      end
    else
      size = -1
    end
    if size == -1 then
      self.list:setNumItems(0)
      self:ShowNoData(301118)
    elseif size == 0 then
      self:ShowNoData()
    else
      self:HideNoData()
      if size < 6 then
        size = 6
      end
      self.list:setNumItems(size)
      if isScrollTop then
        self.list:getScrollPane():scrollTop()
      end
    end
  else
    self.list:setNumItems(0)
    self:ShowNoData(301118)
  end
end

function RankView:OnRemove()
end

function RankView:ShowList()
  self.rankPanel:setVisible(true)
end

function RankView:GetIsShowList()
  return self.rankPanel:isVisible()
end

function RankView:HideList()
  self.rankPanel:setVisible(false)
end

function RankView:ShowNoData(strId)
  self.emptyBg:setVisible(true)
  self.tips:setVisible(true)
  self.list:setVisible(false)
  self.tips:setText(GetS(strId or 301117))
end

function RankView:HideNoData()
  self.emptyBg:setVisible(false)
  self.tips:setVisible(false)
  self.list:setVisible(true)
end

function RankView:ShowNotInitData()
  self.ranktab:setVisible(false)
  self.list:setVisible(false)
  self.tips:setVisible(true)
  self.loadbg:setVisible(true)
  self.emptyBg:setVisible(false)
  self.selfInfo:setVisible(false)
  self.bomBg:setVisible(false)
  self.topBg:setVisible(false)
  self.tips:setText(GetS(301118))
end

function RankView:HideNotInitData()
  self.ranktab:setVisible(true)
  self.list:setVisible(true)
  self.bomBg:setVisible(true)
  self.topBg:setVisible(true)
  self.tips:setVisible(false)
  self.loadbg:setVisible(false)
end

function RankView:ShowMainBtn()
end

function RankView:HideMainBtn()
end

function RankView:ChangeValue(value)
  if type(value) ~= "number" then
    return "0"
  end
  local str = ""
  if value < 0 then
    str = "-"
    value = -value
  end
  if isAbroadEvn() then
    if 1000000000 <= value then
      str = str .. math.floor(value / 10000000) / 100 .. "B"
    elseif 1000000 <= value then
      str = str .. tostring(math.floor(value / 10000) / 100) .. "M"
    else
      str = str .. tostring(math.floor(value * 100) / 100)
    end
  elseif 100000000 <= value then
    str = str .. math.floor(value / 1000000) / 100 .. "e"
  elseif 1000000 <= value then
    str = str .. tostring(math.floor(value / 100) / 100) .. "w"
  else
    str = str .. tostring(math.floor(value * 100) / 100)
  end
  return str
end
