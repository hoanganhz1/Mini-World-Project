local dailyPageWeekendGiftNodeView = Class("dailyPageWeekendGiftNodeView", ClassList.activityMainPageNodeView)
local instance

function dailyPageWeekendGiftNodeView:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageWeekendGiftNodeView.instance()
  end
  return instance
end

function dailyPageWeekendGiftNodeView:GetViewItem(root)
  self.super.GetViewItem(self, root)
  local widgets = {
    node_root = self.root,
    loader_bg = self.root:getChild("m1_loader_bg"),
    btn_weekend_help = self.root:getChild("btn_weekend_help"),
    down_reward01Icon_loader = self.root:getChildByPath("down_reward01.m1_icon_loader"),
    down_reward02Icon_loader = self.root:getChildByPath("down_reward02.m1_icon_loader"),
    down_reward03Icon_loader = self.root:getChildByPath("down_reward03.m1_icon_loader"),
    up_reward01Icon_loader = self.root:getChildByPath("up_reward01.m1_icon_loader"),
    up_reward02Icon_loader = self.root:getChildByPath("up_reward02.m1_icon_loader"),
    up_reward03Icon_loader = self.root:getChildByPath("up_reward03.m1_icon_loader"),
    btn_weekend_check01 = self.root:getChild("Btn_weekend_check01"),
    btn_weekend_check02 = self.root:getChild("Btn_weekend_check02"),
    btn_weekend_check03 = self.root:getChild("Btn_weekend_check03"),
    title_Time = self.root:getChild("m1_Title_Time"),
    up_reward04Icon_loader = self.root:getChildByPath("up_reward04.m1_icon_loader"),
    up_reward05Icon_loader = self.root:getChildByPath("up_reward05.m1_icon_loader"),
    up_reward06Icon_loader = self.root:getChildByPath("up_reward06.m1_icon_loader"),
    btn_weekend_open = self.root:getChild("btn_weekend_open"),
    text_weekend_open = self.root:getChild("btn_weekend_open"):getChild("n1"),
    frame_Tips = self.root:getChild("m1_Frame_Tips"),
    btn_debug_help = self.root:getChild("btn_debug_help"),
    n_img_weekend_title = self.root:getChild("n_img_weekend_title"),
    Title_info06_1 = self.root:getChild("Title_info06_1"),
    Title_info06_2 = self.root:getChild("Title_info06_2"),
    ctr_giftLevel = self.root:getController("TpLevel"),
    ctr_initLevel = self.root:getController("initlevel"),
    text_tipsInfo = self.root:getChild("Title_info03"),
    ctr_tipPos = self.root:getController("ctr_tipPos")
  }
  self.widgets = widgets
  self.widgets.levelRewardsLoaderList = {
    [1] = {
      cur = {
        self.widgets.up_reward01Icon_loader,
        self.widgets.up_reward02Icon_loader,
        self.widgets.up_reward03Icon_loader
      },
      next = {
        self.widgets.down_reward01Icon_loader,
        self.widgets.down_reward02Icon_loader,
        self.widgets.down_reward03Icon_loader
      }
    },
    [2] = {
      cur = {
        self.widgets.up_reward01Icon_loader,
        self.widgets.up_reward02Icon_loader,
        self.widgets.up_reward03Icon_loader
      },
      next = {
        self.widgets.down_reward01Icon_loader,
        self.widgets.down_reward02Icon_loader,
        self.widgets.down_reward03Icon_loader
      }
    },
    [3] = {
      cur = {
        self.widgets.up_reward04Icon_loader,
        self.widgets.up_reward05Icon_loader,
        self.widgets.up_reward06Icon_loader
      },
      next = {}
    }
  }
end

function dailyPageWeekendGiftNodeView:InitView()
  self.widgets.node_root:setVisible(true)
  self.widgets.loader_bg:setURL("ui/mobile/texture0/bigtex/bg_weekend.jpg")
  if self.widgets.n_img_weekend_title then
    local imgName = "img_weekend_title_" .. tostring(get_game_lang())
    self.widgets.n_img_weekend_title:setIcon("ui://activityPopup_weekend/Popup_weekend/" .. imgName)
  end
  self.widgets.text_weekend_open:setText(GetS(1000610))
  self:TextEscapeCharConvert(self.widgets.Title_info06_1)
  self:TextEscapeCharConvert(self.widgets.Title_info06_2)
end

function dailyPageWeekendGiftNodeView:HideView()
  self.widgets.node_root:setVisible(false)
end

function dailyPageWeekendGiftNodeView:DisplayView(enable)
  self.widgets.node_root:setVisible(enable)
end

function dailyPageWeekendGiftNodeView:TextEscapeCharConvert(obj)
  local text = tolua.cast(obj, "miniui.GComponent")
  local str = GetS(1000238)
  str = string.gsub(str, "\\n", "\n")
  text:setText(str)
end

function dailyPageWeekendGiftNodeView:SetRewardLevel(giftLevel, curRewards, nextRewards)
  self.widgets.ctr_giftLevel:setSelectedIndex(giftLevel - 1)
  local levelRewardsLoaders = self.widgets.levelRewardsLoaderList[giftLevel]
  for idx, rewardLoader in ipairs(levelRewardsLoaders.cur) do
    rewardLoader:setVisible(false)
    if curRewards[idx] then
      rewardLoader:setVisible(true)
      rewardLoader:setTexture(MiniuiGetItemIconTexture(curRewards[idx].itemId))
    end
  end
  for idx, rewardLoader in ipairs(levelRewardsLoaders.next) do
    rewardLoader:setVisible(false)
    if nextRewards[idx] then
      rewardLoader:setVisible(true)
      rewardLoader:setTexture(MiniuiGetItemIconTexture(nextRewards[idx].itemId))
    end
  end
end

function dailyPageWeekendGiftNodeView:SetFirstWeekend(idx)
  self.widgets.ctr_initLevel:setSelectedIndex(idx)
end

function dailyPageWeekendGiftNodeView:InitNotifyOption(data)
  if data.push == 0 and data.calendar == 0 then
    if data.gift_level == 1 then
      self.widgets.ctr_tipPos:setSelectedIndex(1)
    else
      self.widgets.ctr_tipPos:setSelectedIndex(0)
    end
  elseif data.push == 0 then
    self.widgets.ctr_tipPos:setSelectedIndex(0)
  elseif data.calendar == 0 then
    self.widgets.ctr_tipPos:setSelectedIndex(2)
  else
    self.widgets.frame_Tips:setVisible(false)
  end
  self:SetNotifyBtnStatus(data)
  self:ShowNotifyTips(2)
end

function dailyPageWeekendGiftNodeView:SetNotifyBtnStatus(data)
  self.widgets.btn_weekend_check01:getController("c1"):setSelectedIndex(data.push)
  self.widgets.btn_weekend_check02:getController("c1"):setSelectedIndex(data.push)
  self.widgets.btn_weekend_check03:getController("c1"):setSelectedIndex(data.calendar)
end

function dailyPageWeekendGiftNodeView:UpdateReceiveBtn(data)
  if data.isOpen then
    if data.rotateLevel == 0 then
      self.root:getController("giftBtn"):setSelectedIndex(2)
    else
      self.root:getController("giftBtn"):setSelectedIndex(1)
      if data.push == 0 then
        self.widgets.text_tipsInfo:setText(GetS(1000229))
      elseif data.calendar == 0 then
        self.widgets.text_tipsInfo:setText(GetS(1000230))
      else
        self.widgets.text_tipsInfo:setText(GetS(1000232))
      end
      return
    end
  else
    self.root:getController("giftBtn"):setSelectedIndex(0)
    self.widgets.title_Time:setText(GetInst("WeekendPackagev2DataManager"):GetCountDownTime())
  end
  if data.push == 0 then
    self.widgets.text_tipsInfo:setText(GetS(1000229))
  elseif data.calendar == 0 then
    self.widgets.text_tipsInfo:setText(GetS(1000230))
  else
    self.widgets.text_tipsInfo:setText(GetS(1000231))
  end
end

function dailyPageWeekendGiftNodeView:ShowNotifyTips(timeout)
  self.widgets.frame_Tips:setVisible(true)
  GetInst("MiniUIScheduler"):regPrivate(self.root, cc.handler(self, self.HideNotifyTips), timeout, 1, 0, false)
end

function dailyPageWeekendGiftNodeView:HideNotifyTips()
  self.widgets.frame_Tips:setVisible(false)
end
