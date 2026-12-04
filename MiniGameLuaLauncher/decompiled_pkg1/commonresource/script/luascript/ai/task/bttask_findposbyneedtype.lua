return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local obj = controller.target.get()
    local id, posX, posY, posZ = 0, 0, 0, 0
    local bempty = controller.subparam.bempty or false
    local searchType = controller.subparam.searchType
    local equipslot = controller.subparam.equipslot or 0
    local findboxid = controller.subparam.findboxid or 0
    if not searchType then
      return controller.fail()
    end
    if 100 <= searchType then
      id, posX, posY, posZ = AIFunctionMgr:hasitemByType(obj, searchType, posX, posY, posZ, equipslot, findboxid)
    elseif 2 < searchType then
      id, posX, posY, posZ = AIFunctionMgr:GetNearBlockPosByType(obj, searchType, posX, posY, posZ, bempty)
    else
      id, posX, posY, posZ = AIFunctionMgr:hasitemByType(obj, searchType, posX, posY, posZ, equipslot, findboxid)
    end
    if 0 < id then
      controller.bb.set(controller.subparam.bbkey_itemid, id)
      controller.bb.set(controller.subparam.bbkey_targetpos, {
        x = posX,
        y = posY,
        z = posZ
      })
      return controller.success()
    end
    return controller.fail()
  end
}
