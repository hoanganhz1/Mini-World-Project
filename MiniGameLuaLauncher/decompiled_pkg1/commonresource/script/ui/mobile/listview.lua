listviewMgr = {}
listviewMgr = {
  functable = {},
  functablemuti = {},
  createListItem = function(self, name, tmpname, parentname, clientid, tmptypename)
    if not UIFrameMgr then
      return nil
    end
    tmptypename = tmptypename and tmptypename or "Frame"
    local listitem = UIFrameMgr:CreateFrameByTemplate(tmptypename, name, tmpname, parentname)
    if clientid ~= nil then
      listitem:SetClientID(clientid)
    end
    return listitem
  end,
  createListItemAsync = function(self, name, tmpname, parentname, clientid, idx, func, tmptypename)
    local listitem = UIFrameMgr:FindLayoutFrame(name)
    if listitem then
      if func then
        func(idx, name)
      end
    else
      table.insert(self.functable, {
        name = name,
        tmpname = tmpname,
        parentname = parentname,
        clientid = clientid,
        idx = idx,
        func = func,
        tmptypename = tmptypename
      })
      
      local function callback()
        if #self.functable <= 0 then
          return
        end
        local info = self.functable[1]
        self:createListItem(info.name, info.tmpname, info.parentname, info.clientid, info.tmptypename)
        if info.func then
          info.func(info.idx, info.name)
        end
        table.remove(self.functable, 1)
      end
      
      threadpool:delay(0.1 * #self.functable, callback)
    end
  end,
  createListItemsAsync = function(self, datatab)
    if not datatab or #datatab == 0 then
      return
    end
    local listitem, datainfo
    local tab = {}
    for i = 1, #datatab do
      datainfo = datatab[i]
      listitem = UIFrameMgr:FindLayoutFrame(datainfo.name)
      if listitem and datainfo.func then
        datainfo.func(datainfo.idx, datainfo.name)
      else
        table.insert(tab, datainfo)
      end
    end
    if 0 < #tab then
      table.insert(self.functablemuti, tab)
      
      local function callback()
        if #self.functablemuti <= 0 then
          return
        end
        local infotab = self.functablemuti[1]
        if #infotab <= 0 then
          return
        end
        local info
        for i = 1, #infotab do
          info = infotab[i]
          self:createListItem(info.name, info.tmpname, info.parentname, info.clientid, info.tmptypename)
          if info.func then
            info.func(info.idx, info.name)
          end
        end
        table.remove(self.functablemuti, 1)
      end
      
      threadpool:delay(0.1 * #self.functablemuti, callback)
    end
  end
}
