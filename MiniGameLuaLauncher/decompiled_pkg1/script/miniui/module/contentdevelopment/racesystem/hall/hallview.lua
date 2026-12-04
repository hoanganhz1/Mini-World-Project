local hallView = Class("hallView", ClassList.UIBaseView)

function hallView:Create(param)
  return ClassList.hallView.new(param)
end

function hallView:Init(param)
  self.super:Init(param)
end

function hallView:InitView()
end

function hallView:SetEvent(param)
  local com = {
    {
      ico = self.widgets.event1:getChild("ico")
    },
    {
      ico = self.widgets.event2:getChild("ico")
    }
  }
  for i = 1, #com do
    GetInst("RaceSystemServer"):DownIcoSet(com[i].ico, param[i].cover)
  end
end

function hallView:SetComtent(param)
  local com = {
    {
      title = self.widgets.comtent1:getChild("title"),
      ico = self.widgets.comtent1:getChild("ico"),
      name = self.widgets.comtent1:getChild("name")
    },
    {
      title = self.widgets.comtent2:getChild("title"),
      ico = self.widgets.comtent2:getChild("ico"),
      name = self.widgets.comtent2:getChild("name")
    }
  }
  for i = 1, #com do
    com[i].title:setText(param[i].subTitle)
    com[i].name:setText(param[i].title)
    GetInst("RaceSystemServer"):DownIcoSet(com[i].ico, param[i].cover)
  end
end

function hallView:SetWorks(param)
  local haveTitle = false
  local Title = ""
  if 0 < #param and param[1].title and false == param[1].title then
    haveTitle = true
    Title = param[1].title
  end
  if haveTitle then
    self.widgets.worksTitle:setText(Title)
    self.widgets.type:setSelectedIndex(0)
    works:setHeight(218)
  else
    self.widgets.type:setSelectedIndex(1)
    local works = self.root:getChild("works")
    works:setHeight(205)
  end
  self.widgets.worksN2:setNumItems(#param)
end

function hallView:SetRecommemd(param)
  self.widgets.recommemdTitle:setText(param.recommendReason)
  self.widgets.recommemdRecommendedname(param.nickname)
  RaceSystemSetIcoAndFrame(self.widgets.recommemdN5Ico, self.widgets.recommemdN5IcoFrame, param.uin)
  self.widgets.recommemdMaplist:setNumItems(#param.worksList)
end

function hallView:SetMessage(param)
  local com = {
    {
      message = self.widgets.message1:getChild("message")
    },
    {
      message = self.widgets.message2:getChild("message")
    }
  }
  for i = 1, #com do
    com[i].message:setText(param.noticeList[i].title)
  end
end

function hallView:setPersonal(param)
  if 0 == param.isDeveloper then
    self.widgets.deverCtrl:setSelectedIndex(0)
  elseif 1 == param.isDeveloper then
    self.widgets.deverCtrl:setSelectedIndex(1)
  end
  if 0 < #param.workslist then
    self.widgets.mapCountCtrl:setSelectedIndex(1)
  else
    self.widgets.mapCountCtrl:setSelectedIndex(0)
  end
  RaceSystemSetIcoAndFrame(self.widgets.personalN0Ico, self.widgets.personalN0IcoFrame, param.uin)
  local leve = "\229\188\128\229\143\145\232\128\133Lv" .. param.developerLevel
  self.widgets.lv:setText(leve)
  self.widgets.personalName:setText(param.nickname)
  self.widgets.win:setText(tostring(param.awardCount))
  local contribute = "\229\143\130\232\181\155\230\138\149\231\168\191\239\188\136" .. #param.workslist .. "\239\188\137"
  self.widgets.contribute:setText(contribute)
  self.widgets.personalMaplist:setNumItems(#param.workslist)
end
