local Log = print
local math_floor = math.floor
local vox_is_busy = false

function check_if_vox_msg(szPlayerMsg)
  if string.sub(szPlayerMsg, 1, 10) == "/miniwvox:" then
    if CurWorld:isCreativeMode() or CurWorld:isGameMakerMode() then
      import_vox(szPlayerMsg)
    end
    return 1
  end
  return 0
end

function close_room_vox_busy()
  vox_is_busy = false
end

function import_vox(vox_id_)
  local vox_id_ = string.sub(vox_id_, 11)
  Log("import_vox2 = " .. (vox_id_ or "empty"))
  if vox_is_busy then
    ShowGameTips("vox still busy")
    return
  end
  local url_ = g_http_root_map .. "miniw/voxel_bridge?act=read_data&key=" .. vox_id_ .. "&" .. http_getS1Map()
  ns_http.func.rpc(url_, cb_get_vox_data)
end

function cb_get_vox_data(data_)
  if type(data_) ~= "table" then
    return
  end
  if data_.ret == 0 and type(data_.data) == "string" then
    ShowGameTips("begin place box")
    local pos_ = CurMainPlayer:getPosition()
    Log("xyz=", pos_.x, pos_.y, pos_.z)
    local play_pos_x_ = math_floor(pos_.x / 100)
    local play_pos_y_ = math_floor(pos_.y / 100)
    local play_pos_z_ = math_floor(pos_.z / 100)
    local dir_ = CurMainPlayer:getFreeStandPlaceDir()
    local vox_list_ = split(data_.data, ";")
    if 2 <= #vox_list_ then
      vox_is_busy = true
      threadpool:work(function()
        for i = 9, #vox_list_ do
          local pos_list_ = split(vox_list_[i], ",")
          if #pos_list_ == 4 then
            local x = play_pos_x_
            local y = play_pos_y_ + (tonumber(pos_list_[2]) or 0)
            local z = play_pos_z_
            local c = tonumber(pos_list_[4]) or 1
            if dir_ == 0 or dir_ == 1 or dir_ == 15 then
              x = play_pos_x_ + (tonumber(pos_list_[1]) or 0)
              z = play_pos_z_ + (tonumber(pos_list_[3]) or 0) + 1
            elseif dir_ == 7 or dir_ == 8 or dir_ == 9 then
              x = play_pos_x_ - (tonumber(pos_list_[1]) or 0)
              z = play_pos_z_ - (tonumber(pos_list_[3]) or 0) - 1
            elseif dir_ == 3 or dir_ == 4 or dir_ == 5 then
              x = play_pos_x_ + (tonumber(pos_list_[3]) or 0) + 1
              z = play_pos_z_ - (tonumber(pos_list_[1]) or 0)
            else
              if dir_ == 11 or dir_ == 12 or dir_ == 13 then
                x = play_pos_x_ - (tonumber(pos_list_[3]) or 0) - 1
                z = play_pos_z_ + (tonumber(pos_list_[1]) or 0)
              else
              end
            end
            placeBlockByColor(x, y, z, c)
            if i % 8 == 0 then
              threadpool:wait(0)
            end
          end
          if i % 200 == 0 then
            ShowGameTips("progress:" .. math.floor(i * 100 / #vox_list_) .. "%")
          end
        end
        ShowGameTips("place all ok!")
        vox_is_busy = false
      end)
    end
  elseif type(data_.msg) == "string" then
    ShowGameTips(data_.msg)
  end
end

function placeBlockByColor(block_pos_x_, block_pos_y_, block_pos_z_, color_)
  local color_block_id_, data_id_ = GetBlockFromColor(color_)
  CurMainPlayer:placeBlock(color_block_id_, block_pos_x_, block_pos_y_, block_pos_z_, DIR_POS_Z)
  CurWorld:setBlockData(block_pos_x_, block_pos_y_, block_pos_z_, data_id_)
end
