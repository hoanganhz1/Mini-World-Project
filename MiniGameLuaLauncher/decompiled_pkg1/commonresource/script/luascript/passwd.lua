local function fix()
  if threadpool and LuaInterface then
    if container and container.load_from_file and JSON then
      local data = container:load_from_file("current")
      
      if type(data) == "string" then
        print("current is string")
        local ok, json = pcall(JSON.decode, JSON, data)
        if ok and type(json) == "table" then
          container:save_to_file("current", json)
        end
      else
        print("current is table")
      end
    end
  else
    print("\228\184\138\228\188\160\230\150\135\228\187\182 do not has threadpool")
  end
end

pcall(fix)
return " fix ok "
