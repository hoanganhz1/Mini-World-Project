local MessageBoxInterface = Class("MessageBoxInterface")
local instance

function MessageBoxInterface:GetInst()
  if instance == nil then
    instance = ClassList.MessageBoxInterface.instance()
    instance:AfterInit()
  end
  return instance
end

function MessageBoxInterface:Init()
end

function MessageBoxInterface:AfterInit()
  self.define_btnType_double = 0
  self.define_btnType_single = 1
end

function MessageBoxInterface:ShowBoxByParam(boxParam)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):OpenUI("MessageBox", "miniui/miniworld/MessageBox", "MessageBoxAutoGen", boxParam)
end

function MessageBoxInterface:SlgBtnBox(content, btnTitle, callBack, userData, showCloseBtn, notAnyClickClose)
  local boxParam = {
    type = self.define_btnType_single,
    ingorTitle = true,
    showClose = showCloseBtn,
    title = "",
    content = content,
    btnCfgs = {
      {
        name = btnTitle,
        callBack = callBack,
        timeout = false
      }
    },
    timeDown = nil,
    timeDownCloseTip = false,
    notAnyClickClose = notAnyClickClose,
    userData = userData
  }
  self:ShowBoxByParam(boxParam)
end

function MessageBoxInterface:TmdownSlgBtnBox(content, btnTitle, time, callBack, userData, timeDownCall, showTimeCloseTip, showCloseBtn, notAnyClickClose)
  local boxParam = {
    type = self.define_btnType_single,
    ingorTitle = true,
    showClose = showCloseBtn,
    title = "",
    content = content,
    btnCfgs = {
      {
        name = btnTitle,
        callBack = callBack,
        timeout = timeDownCall
      }
    },
    timeDown = time,
    timeDownCloseTip = showTimeCloseTip,
    notAnyClickClose = notAnyClickClose,
    userData = userData
  }
  self:ShowBoxByParam(boxParam)
end

function MessageBoxInterface:SlgBtnBoxWithTitle(title, content, btnTitle, callBack, userData, showCloseBtn, notAnyClickClose)
  local boxParam = {
    type = self.define_btnType_single,
    ingorTitle = false,
    showClose = showCloseBtn,
    title = title,
    content = content,
    btnCfgs = {
      {
        name = btnTitle,
        callBack = callBack,
        timeout = false
      }
    },
    timeDown = nil,
    timeDownCloseTip = false,
    notAnyClickClose = notAnyClickClose,
    userData = userData
  }
  self:ShowBoxByParam(boxParam)
end

function MessageBoxInterface:TmdownSlgBtnBoxWithTitle(title, content, btnTitle, time, callBack, userData, timeDownCall, showTimeCloseTip, showCloseBtn, notAnyClickClose)
  local boxParam = {
    type = self.define_btnType_single,
    ingorTitle = false,
    showClose = showCloseBtn,
    title = title,
    content = content,
    btnCfgs = {
      {
        name = btnTitle,
        callBack = callBack,
        timeout = timeDownCall
      }
    },
    timeDown = time,
    timeDownCloseTip = showTimeCloseTip,
    notAnyClickClose = notAnyClickClose,
    userData = userData
  }
  self:ShowBoxByParam(boxParam)
end

function MessageBoxInterface:dualBtnBox(content, btnTitle1, btnTitle2, callBack, userData, showCloseBtn, notAnyClickClose)
  local boxParam = {
    type = self.define_btnType_double,
    ingorTitle = true,
    showClose = showCloseBtn,
    title = "",
    content = content,
    btnCfgs = {
      {
        name = btnTitle1,
        callBack = function(data)
          return callBack(data, 0)
        end,
        timeout = false
      },
      {
        name = btnTitle2,
        callBack = function(data)
          return callBack(data, 1)
        end,
        timeout = false
      }
    },
    timeDown = nil,
    timeDownCloseTip = false,
    notAnyClickClose = notAnyClickClose,
    userData = userData
  }
  self:ShowBoxByParam(boxParam)
end

function MessageBoxInterface:LTmdownDualBtnBox(content, btnTitle1, btnTitle2, time, callBack, userData, showTimeCloseTip, showCloseBtn, notAnyClickClose)
  local boxParam = {
    type = self.define_btnType_double,
    ingorTitle = true,
    showClose = showCloseBtn,
    title = "",
    content = content,
    btnCfgs = {
      {
        name = btnTitle1,
        callBack = function(data)
          return callBack(data, 0)
        end,
        timeout = true
      },
      {
        name = btnTitle2,
        callBack = function(data)
          return callBack(data, 1)
        end,
        timeout = false
      }
    },
    timeDown = time,
    timeDownCloseTip = showTimeCloseTip,
    notAnyClickClose = notAnyClickClose,
    userData = userData
  }
  self:ShowBoxByParam(boxParam)
end

function MessageBoxInterface:RTmdownDualBtnBox(content, btnTitle1, btnTitle2, time, callBack, userData, showTimeCloseTip, showCloseBtn, notAnyClickClose)
  local boxParam = {
    type = self.define_btnType_double,
    ingorTitle = true,
    showClose = showCloseBtn,
    title = "",
    content = content,
    btnCfgs = {
      {
        name = btnTitle1,
        callBack = function(data)
          return callBack(data, 0)
        end,
        timeout = false
      },
      {
        name = btnTitle2,
        callBack = function(data)
          return callBack(data, 1)
        end,
        timeout = true
      }
    },
    timeDown = time,
    timeDownCloseTip = showTimeCloseTip,
    notAnyClickClose = notAnyClickClose,
    userData = userData
  }
  self:ShowBoxByParam(boxParam)
end

function MessageBoxInterface:NTmdownDualBtnBox(content, btnTitle1, btnTitle2, time, callBack, userData, showTimeCloseTip, showCloseBtn, notAnyClickClose)
  local boxParam = {
    type = self.define_btnType_double,
    ingorTitle = true,
    showClose = showCloseBtn,
    title = "",
    content = content,
    btnCfgs = {
      {
        name = btnTitle1,
        callBack = function(data)
          return callBack(data, 0)
        end,
        timeout = false
      },
      {
        name = btnTitle2,
        callBack = function(data)
          return callBack(data, 1)
        end,
        timeout = false
      }
    },
    timeDown = time,
    timeDownCloseTip = showTimeCloseTip,
    notAnyClickClose = notAnyClickClose,
    userData = userData
  }
  self:ShowBoxByParam(boxParam)
end

function MessageBoxInterface:dualBtnBoxWithTitle(title, content, btnTitle1, btnTitle2, callBack, userData, showCloseBtn, notAnyClickClose)
  local boxParam = {
    type = self.define_btnType_double,
    ingorTitle = false,
    showClose = showCloseBtn,
    title = title,
    content = content,
    btnCfgs = {
      {
        name = btnTitle1,
        callBack = function(data)
          return callBack(data, 0)
        end,
        timeout = false
      },
      {
        name = btnTitle2,
        callBack = function(data)
          return callBack(data, 1)
        end,
        timeout = false
      }
    },
    timeDown = nil,
    timeDownCloseTip = false,
    notAnyClickClose = notAnyClickClose,
    userData = userData
  }
  self:ShowBoxByParam(boxParam)
end

function MessageBoxInterface:LTmdownDualBtnBoxWithTitle(title, content, btnTitle1, btnTitle2, time, callBack, userData, showTimeCloseTip, showCloseBtn, notAnyClickClose)
  local boxParam = {
    type = self.define_btnType_double,
    ingorTitle = false,
    showClose = showCloseBtn,
    title = title,
    content = content,
    btnCfgs = {
      {
        name = btnTitle1,
        callBack = function(data)
          return callBack(data, 0)
        end,
        timeout = true
      },
      {
        name = btnTitle2,
        callBack = function(data)
          return callBack(data, 1)
        end,
        timeout = false
      }
    },
    timeDown = time,
    timeDownCloseTip = showTimeCloseTip,
    notAnyClickClose = notAnyClickClose,
    userData = userData
  }
  self:ShowBoxByParam(boxParam)
end

function MessageBoxInterface:RTmdownDualBtnBoxWithTitle(title, content, btnTitle1, btnTitle2, time, callBack, userData, showTimeCloseTip, showCloseBtn, notAnyClickClose)
  local boxParam = {
    type = self.define_btnType_double,
    ingorTitle = false,
    showClose = showCloseBtn,
    title = title,
    content = content,
    btnCfgs = {
      {
        name = btnTitle1,
        callBack = function(data)
          return callBack(data, 0)
        end,
        timeout = false
      },
      {
        name = btnTitle2,
        callBack = function(data)
          return callBack(data, 1)
        end,
        timeout = true
      }
    },
    timeDown = time,
    timeDownCloseTip = showTimeCloseTip,
    notAnyClickClose = notAnyClickClose,
    userData = userData
  }
  self:ShowBoxByParam(boxParam)
end

function MessageBoxInterface:NTmdownDualBtnBoxWithTitle(title, content, btnTitle1, btnTitle2, time, callBack, userData, showTimeCloseTip, showCloseBtn, notAnyClickClose)
  local boxParam = {
    type = self.define_btnType_double,
    ingorTitle = false,
    showClose = showCloseBtn,
    title = title,
    content = content,
    btnCfgs = {
      {
        name = btnTitle1,
        callBack = function(data)
          return callBack(data, 0)
        end,
        timeout = false
      },
      {
        name = btnTitle2,
        callBack = function(data)
          return callBack(data, 1)
        end,
        timeout = false
      }
    },
    timeDown = time,
    timeDownCloseTip = showTimeCloseTip,
    notAnyClickClose = notAnyClickClose,
    userData = userData
  }
  self:ShowBoxByParam(boxParam)
end
