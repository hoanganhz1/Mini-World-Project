local TemplateDisplayMgr = Class("TemplateDisplayMgr")
local instance

function TemplateDisplayMgr:GetInst()
  if instance == nil then
    instance = ClassList.TemplateDisplayMgr.instance()
  end
  return instance
end

function TemplateDisplayMgr:Init()
  self.define = {}
  self.define.rootframe = getglobal("TemplateDisplay")
  self.define.infoframe = getglobal("TemplateDisplayItemInfo")
  self.define.templateList = {
    {
      title = "\229\133\168\229\177\143",
      isFullScreen = true,
      list = {
        "t_board_f_h",
        "t_board_f"
      }
    },
    {
      title = "\229\133\179\233\151\173",
      list = {
        "t_btn_close",
        "t_btn_close_b"
      }
    },
    {
      title = "\229\188\128\229\133\179",
      list = {
        "t_btn_switch",
        "t_btn_switch_g"
      }
    },
    {
      title = "\233\187\132\232\137\178\230\140\137\233\146\174",
      list = {
        "t_btn_sy",
        "t_btn_sy_i",
        "t_btn_my_i",
        "t_btn_by",
        "t_btn_by_i",
        "t_btn_by_i2",
        "t_btn_by_bi",
        "t_btn_sby",
        "t_btn_sby_i1"
      }
    },
    {
      title = "\231\186\162\232\137\178\230\140\137\233\146\174",
      list = {
        "t_btn_sr",
        "t_btn_sr_i",
        "t_btn_mr",
        "t_btn_mr_i",
        "t_btn_br",
        "t_btn_br_i",
        "t_btn_sbr_i2"
      }
    },
    {
      title = "\232\147\157\232\137\178\230\140\137\233\146\174",
      list = {
        "t_btn_sb",
        "t_btn_mb",
        "t_btn_mb_i",
        "t_btn_bb",
        "t_btn_bb_i",
        "t_btn_bb_i2",
        "t_btn_sbb",
        "t_btn_sbb_i1",
        "t_btn_sbb_i2"
      }
    },
    {
      title = "\230\169\153\232\137\178\230\140\137\233\146\174",
      list = {
        "t_btn_so",
        "t_btn_bo",
        "t_btn_bo_i"
      }
    },
    {
      title = "\231\153\189\232\137\178\230\140\137\233\146\174",
      list = {
        "t_btn_se",
        "t_btn_me",
        "t_btn_be",
        "t_btn_be_i",
        "t_btn_sbe"
      }
    },
    {
      title = "\228\184\164\230\128\129\230\140\137\233\146\174",
      list = {
        "t_btn_20",
        "t_btn_20g_i",
        "t_btn_22g",
        "t_btn_22g_i",
        "t_btn_24g",
        "t_btn_18e",
        "t_btn_18e_i",
        "t_btn_24e",
        "t_btn_24e_i",
        "t_btn_f3_h",
        "t_sbtn_mb_e",
        "t_sbtn_bo_i_e"
      }
    },
    {
      title = "tab\230\140\137\233\146\174",
      list = {
        "t_tab_s2_h",
        "t_tab_s",
        "t_tab_f",
        "t_tab_f_i",
        "t_tab_u",
        "t_tab_s2",
        "t_tab_p"
      }
    },
    {
      title = "\231\189\174\231\129\176",
      list = {
        "t_sbtn_sy_g",
        "t_sbtn_mb_g",
        "t_sbtn_mr_i_g",
        "t_sbtn_mb_i_g",
        "t_sbtn_bb_g",
        "t_sbtn_by_g",
        "t_sbtn_bb_i_g"
      }
    },
    {
      title = "\229\133\182\229\174\131",
      list = {
        "t_head",
        "t_screen",
        "t_sbtn_f3_i",
        "t_sbtn_f3",
        "t_sbtn_dl_s"
      }
    },
    {
      title = "\229\188\185\231\170\151",
      isFullScreen = true,
      list = {
        "t_popup_nt",
        "t_popup_gt",
        "t_popup_bt",
        "t_popup_bt_b",
        "t_popup_bt_b_h",
        "t_frame_gt"
      }
    }
  }
  getglobal("TemplateDisplayTitleFrameName"):SetText("\230\168\161\230\157\191\229\177\149\231\164\186")
  self.widget = {}
  self.widget.itemList = {}
  self:CreateTemplateObj()
end

function TemplateDisplayMgr:CreateTemplateObj()
  local parentname = "TemplateDisplayBox"
  local index = 0
  local windowH = getglobal("TemplateDisplay"):GetRealHeight()
  local windowW = getglobal("TemplateDisplay"):GetRealWidth()
  for i = 1, #self.define.templateList do
    self.widget.itemList[i] = {}
    self.widget.itemList[i].list = {}
    local linename = parentname .. "Group" .. i .. "Line"
    local lineobj = UIFrameMgr:CreateFrameByTemplate("Button", linename, "TemplateDisplayLineTemp", parentname)
    self.widget.itemList[i].lineobj = lineobj
    getglobal(linename):SetText(self.define.templateList[i].title)
    for j = 1, #self.define.templateList[i].list do
      local itemname = parentname .. "Group" .. i .. "Item" .. j
      local item = self:CreateItem(itemname)
      if item then
        local template = self.define.templateList[i].list[j]
        local cellname = template .. "_Obj"
        local uiobj = UIFrameMgr:CreateFrameByTemplate("Button", cellname, template, itemname)
        if uiobj then
          uiobj:Show()
          uiobj:SetPoint("topleft", itemname, "topleft", 0, 30)
          item:SetClientID(i * 1000 + j)
          if self.define.templateList[i].isFullScreen then
            uiobj:SetHeight(windowH)
            uiobj:SetWidth(windowW)
          end
          local node = {}
          node.item = item
          node.template = template
          node.childenBtn = uiobj
          table.insert(self.widget.itemList[i].list, node)
        end
      end
    end
  end
end

function TemplateDisplayMgr:CreateItem(itemname)
  local parentname = "TemplateDisplayBox"
  local template = "TemplateDisplayItemTemp"
  local item = UIFrameMgr:CreateFrameByTemplate("Button", itemname, template, parentname)
  item:Show()
  return item
end

function TemplateDisplayMgr:Layout()
  local parentname = "TemplateDisplayBox"
  local col = 4
  local offsetX = 50
  local offsetY = 50
  local spaceLeft = 0
  local spaceTop = 100
  local lineHeight = 50
  local maxH = 0
  local x = spaceLeft
  local y = spaceTop
  local isNewLine = true
  local lastItemW = 0
  if self.widget.itemList then
    for i = 1, #self.widget.itemList do
      if false == isNewLine then
        x = spaceLeft
        y = y + offsetY + maxH
        lastItemW = 0
        maxH = 0
      end
      local lineobj = self.widget.itemList[i].lineobj
      lineobj:SetPoint("top", parentname .. "Plane", "top", 0, y)
      y = y + lineHeight
      for j = 1, #self.widget.itemList[i].list do
        local item = self.widget.itemList[i].list[j].item
        local childenBtn = self.widget.itemList[i].list[j].childenBtn
        local itemH = childenBtn:GetHeight()
        local itemW = childenBtn:GetWidth()
        x = x + lastItemW
        if 1 < j then
          x = x + offsetX
        end
        if 1280 < x + itemW then
          lastItemW = 0
          y = y + maxH + offsetY
          x = spaceLeft
          maxH = 0
          isNewLine = true
        end
        item:SetPoint("topleft", parentname .. "Plane", "topleft", x, y)
        isNewLine = false
        lastItemW = itemW
        if itemH > maxH then
          maxH = itemH
        end
      end
    end
  end
  local sumHeight = y + maxH + 50
  local plane = getglobal(parentname .. "Plane")
  plane:SetHeight(sumHeight)
end

function OpenTemplateFrameByCPP()
  GetInst("TemplateDisplayMgr"):Show()
end

function TemplateDisplayMgr:Show()
  self.define.rootframe:Show()
  self:Layout()
end

function TemplateDisplayMgr:OnCloseBtnClick()
  self.define.infoframe:Hide()
  self.define.rootframe:Hide()
end

function TemplateDisplayMgr:OnItemBoxClick()
  local itemname = this:GetName()
  local index = this:GetClientID()
  local groupIndex = math.floor(index / 1000)
  local insideIndex = index - groupIndex * 1000
  self.define.infoframe:SetPoint("topleft", itemname, "topleft", 0, 30)
  self.define.infoframe:Show()
  local node = self.widget.itemList[groupIndex].list[insideIndex]
  local nameobj = getglobal("TemplateDisplayItemInfoName")
  local text = "template: "
  text = text .. node.template
  nameobj:SetText(text, 240, 240, 240)
end

function TemplateDisplayMgr:TemplateDisplayItemInfo_OnClick()
  self.define.infoframe:Hide()
end

function TemplateDisplayMgr:OptionCommonOptionFrame()
  local param = {}
  param.optionList = {
    {
      txtName = GetS(33032)
    },
    {
      txtName = GetS(33031)
    },
    {
      txtName = GetS(33037)
    },
    {
      txtName = GetS(33036)
    }
  }
  param.txtTitle = GetS(33027)
  param.txtDesc = GetS(33038)
  GetInst("MiniUIManager"):OpenUI("OptionFrame", "miniui/miniworld/ugc_option", "OptionFrameAutoGen", param)
end

function TemplateDisplayMgr:TabBtnOnClick()
  local itemname = this:GetName()
  local checkedName = getglobal(itemname .. "CheckedName")
  local checkedBkg = getglobal(itemname .. "CheckedBG")
  local normalName = getglobal(itemname .. "Name")
  local normalBkg = getglobal(itemname .. "Normal")
  if checkedName:IsShown() then
    checkedName:Hide()
    checkedBkg:Hide()
    normalName:Show()
    normalBkg:Show()
  else
    checkedName:Show()
    checkedBkg:Show()
    normalName:Hide()
    normalBkg:Hide()
  end
end

function TemplateDisplayMgr:Tab2BtnOnClick()
  local itemname = this:GetName()
  local btn = getglobal(itemname)
  local normalName = getglobal(itemname .. "Name")
  local normalNum = getglobal(itemname .. "Num")
  if btn:IsChecked() then
    normalName:SetTextColor(142, 135, 120)
    normalNum:SetTextColor(142, 135, 120)
  else
    normalName:SetTextColor(255, 135, 26)
    normalNum:SetTextColor(255, 135, 26)
  end
end

function TemplateDisplayMgr:OnDropdownBtnClick()
  local y = 0
  local itemH = 50
  local name = this:GetName()
  local list = getglobal("t_screen_ObjList")
  local icon = getglobal("t_screen_ObjBtnDownIcon")
  if list:IsShown() then
    list:Hide()
    icon:Rotate180()
  else
    list:Show()
    icon:Rotate180()
    for i = 1, 4 do
      local itemBkg = getglobal("t_screen_ObjListItem" .. i .. "Bkg")
      local itemName = getglobal("t_screen_ObjListItem" .. i .. "Name")
      if i == 1 then
        itemBkg:Show()
        itemName:SetTextColor(255, 255, 255)
      else
        itemBkg:Hide()
        itemName:SetTextColor(185, 185, 185)
      end
    end
  end
  for index = 1, 4 do
    local item = getglobal("t_screen_ObjListItem" .. index)
    item:SetPoint("top", "t_screen_ObjList", "top", 0, y)
    y = y + itemH
  end
end

function TemplateDisplayMgr:OnFilterItemOnClick()
  local id = this:GetClientID()
  for i = 1, 4 do
    local itemBkg = getglobal("t_screen_ObjListItem" .. i .. "Bkg")
    local itemName = getglobal("t_screen_ObjListItem" .. i .. "Name")
    if i == id then
      itemBkg:Show()
      itemName:SetTextColor(255, 255, 255)
    else
      itemBkg:Hide()
      itemName:SetTextColor(185, 185, 185)
    end
  end
end

function TemplateDisplayMgr:OnTurnGrayClick()
  local name = this:GetName()
  local normalName = name .. "Normal"
  local normal = getglobal(normalName)
  normal:SetGray(true)
  local nameTx = getglobal(name .. "Name")
  nameTx:SetTextColor(55, 54, 50)
end

function TemplateDisplayMgr:OnDownloadClick()
  local name = this:GetName()
  local topName = getglobal(name .. "Name3")
  local nameEnter = getglobal(name .. "Name2")
  nameEnter:Hide()
  topName:Show()
  local progrcessBar = getglobal(name .. "ProgressBarBkg")
  local progrcessBarTex = getglobal(name .. "ProgressTex")
  progrcessBar:Show()
  progrcessBarTex:Show()
  local pic = getglobal(name .. "PicDown")
  local size = getglobal(name .. "Size")
  pic:Hide()
  size:Hide()
  local bg = getglobal(name .. "Normal")
  bg:SetTexUV("btn_mini_red")
  threadpool:wait(0.5)
  progrcessBar:Hide()
  progrcessBarTex:Hide()
  nameEnter:Show()
  topName:Hide()
  bg:SetTexUV("btn_mini_blue")
  threadpool:wait(0.5)
  bg:SetTexUV("btn_mini_yellow")
  pic:Show()
  size:Show()
  nameEnter:Hide()
end

function TemplateDisplayMgr:SwitchTurnGray()
  SwitchBtn_OnMouseUp()
  local name = this:GetName()
  local green = getglobal(name .. "GreenBkg")
  green:SetGray(true)
  local point = getglobal(name .. "Point")
  point:SetGray(true)
  local nameTx = getglobal(name .. "Name")
  nameTx:SetTextColor(55, 54, 50)
end
