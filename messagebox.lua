--
-- MessageBox Widget/Dialog.
-- @copyright Jefferson Gonzalez
-- @license MIT
--

local core = require "core"
local common = require "core.common"
local style = require "core.style"
local Widget = require "widget"
local Button = require "widget.button"
local Label = require "widget.label"

---@class widget.messagebox : widget
---@overload fun(parent?:widget, title?:string, message?:string|widget.styledtext, icon?:widget.messagebox.icontype, icon_color?:renderer.color):widget.messagebox
---@field private title widget.label
---@field private icon widget.label
---@field private message widget.label
---@field private buttons widget.button[]
local MessageBox = Widget:extend()

MessageBox.icon_huge_font = style.icon_font:copy(50 * SCALE)

MessageBox.ICON_ERROR = "X"
MessageBox.ICON_INFO = "i"
MessageBox.ICON_WARNING = "!"

---@alias widget.messagebox.icontype
---|>`MessageBox.ICON_ERROR`
---| `MessageBox.ICON_INFO`
---| `MessageBox.ICON_WARNING`

MessageBox.BUTTONS_OK = 1
MessageBox.BUTTONS_OK_CANCEL = 2
MessageBox.BUTTONS_YES_NO = 3
MessageBox.BUTTONS_YES_NO_CANCEL = 4

---@alias widget.messagebox.buttonstype
---|>`MessageBox.BUTTONS_OK`
---| `MessageBox.BUTTONS_OK_CANCEL`
---| `MessageBox.BUTTONS_YES_NO`
---| `MessageBox.BUTTONS_YES_NO_CANCEL`

---@alias widget.messagebox.onclosehandler fun(self: widget.messagebox, button_id: integer, button: widget.button)

---Constructor
---@param parent widget
---@param title string
---@param message string | widget.styledtext
---@param icon widget.messagebox.icontype
---@param icon_color renderer.color
function MessageBox:new(parent, title, message, icon, icon_color)
  MessageBox.super.new(self, parent)
  self.type_name = "widget.messagebox"
  if not parent then self:set_floating(true, { focus = "show" }) end
  self.draggable = true
  self.scrollable = false
  self.title = Label(self, "")
  self.icon = Label(self, "")
  self.message = Label(self, "", true)
  self.message.scrollable, self.message.clickable = true, true
  self.title.scrollable = false
  self.buttons = {}

  self:set_title(title or "")
  self:set_message(message or "")
  self:set_icon(icon or "", icon_color)
end

---Change the message box title.
---@param text string | widget.styledtext
function MessageBox:set_title(text)
  self.title:set_label(text)
end

---Change the message box icon.
---@param icon widget.messagebox.icontype
---@param color? renderer.color
function MessageBox:set_icon(icon, color)
  if MessageBox.icon_huge_scale ~= SCALE then
    MessageBox.icon_huge_font = style.icon_font:copy(50 * SCALE)
    MessageBox.icon_huge_scale = SCALE
  end
  if not color then
    color = style.text
    if icon == MessageBox.ICON_WARNING then
      color = { common.color "#c7763e" }
    elseif icon == MessageBox.ICON_ERROR then
      color = { common.color "#c73e3e" }
    end
  end
  self.icon:set_label({ MessageBox.icon_huge_font, color, icon })
end

---Change the message box message.
---@param text string | widget.styledtext
function MessageBox:set_message(text)
  self.message_text = text
  self.message:set_label(text)
end

---Adds a new button to the message box.
---@param button_or_label string|widget.button
function MessageBox:add_button(button_or_label)
  if type(button_or_label) == "table" then
    table.insert(self.buttons, button_or_label)
  else
    local button = Button(self, button_or_label)
    table.insert(self.buttons, button)
  end

  local button_id = #self.buttons
  local new_button = self.buttons[button_id]
  local on_click = new_button.on_click
  new_button.on_click = function(this, ...)
    on_click(this, ...)
    self:on_close(button_id, new_button)
  end
end

---Calculate the width of all buttons combined.
---@return number width
function MessageBox:get_buttons_width()
  local width = 0
  if #self.buttons > 0 then
    for _, button in ipairs(self.buttons) do
      width = width + button:get_width()
    end
    -- add padding inbetween buttons
    if #self.buttons > 1 then
      width = width + ((style.padding.x) * (#self.buttons - 1))
    end
  end
  return width
end

---Get the height of biggest button.
---@return number height
function MessageBox:get_buttons_height()
  local height = 0
  if #self.buttons > 0 then
    for _, button in ipairs(self.buttons) do
      height = math.max(height, button:get_height())
    end
  end
  return height
end

---Position the buttons relative to the message.
function MessageBox:reposition_buttons()
  local rows, row, width = {}, {}, 0
  local available = self.size.x - style.padding.x * 2
  for _, button in ipairs(self.buttons) do
    local next_width = width
      + (#row > 0 and style.padding.x or 0)
      + button:get_width()
    if #row > 0 and next_width > available then
      rows[#rows + 1] = { buttons = row, width = width }
      row, width = {}, 0
    end
    width = width + (#row > 0 and style.padding.x or 0) + button:get_width()
    row[#row + 1] = button
  end
  if #row > 0 then
    rows[#rows + 1] = { buttons = row, width = width }
  end
  local height = self:get_buttons_height()
  self.buttons_height = #rows * (height + style.padding.y)
  local top = self.size.y - self.buttons_height
  for i, item in ipairs(rows) do
    local x = (self.size.x - item.width) / 2
    for _, button in ipairs(item.buttons) do
      button:set_position(x, top + (i - 1) * (height + style.padding.y))
      x = x + button:get_width() + style.padding.x
    end
  end
end

---Calculate the MessageBox size, centers it relative to screen and shows it.
function MessageBox:show()
  MessageBox.super.show(self)
  self:update_size_position()
  self:centered()
  if self.floating_options and self.floating_options.focus == "show" then self:focus_next() end
end

---Called when the user clicks one of the buttons in the message box.
---@param button_id integer
---@param button widget.button
---@diagnostic disable-next-line
function MessageBox:on_close(button_id, button)
  self:hide()
end

function MessageBox:on_scale_change(new_scale, prev_scale)
  MessageBox.icon_huge_font = style.icon_font:copy(50 * SCALE)
  MessageBox.icon_huge_scale = SCALE
  self.icon.label[1] = MessageBox.icon_huge_font
  MessageBox.super.on_scale_change(self, new_scale, prev_scale)
end

function MessageBox:update_size_position()
  MessageBox.super.update_size_position(self)
  local px, py = style.padding.x, style.padding.y
  local title_width = self.title:get_content_size()
  local icon_width = self.icon.label[3] ~= "" and self.icon:get_width() or 0
  local natural_width
  if type(self.message_text) == "string" then
    local _, _, width = self.message:draw_text_multiline(
      self.message:get_font(),
      self.message_text,
      0,
      0,
      style.text,
      true
    )
    natural_width = width
  else
    natural_width = self.message:draw_styled_text(self.message_text, 0, 0, true)
  end
  local width = math.min(
    800 * SCALE,
    core.root_view.size.x - px * 4,
    math.max(
      320 * SCALE,
      natural_width + icon_width + px * 3,
      title_width + px * 2,
      self:get_buttons_width() + px * 2
    )
  )
  self:set_size(math.max(1, width), math.max(1, self.size.y))
  self.title:set_position(px / 2, py / 2)
  self.title:set_size(self.size.x - px, self.title:get_font():get_height())
  local top = self.title:get_bottom() + py * 2
  self.icon:set_position(px, top)
  local left = px + (icon_width > 0 and icon_width + px / 2 or 0)
  self.message:set_position(left, top)
  self.message:set_size(math.max(1, self.size.x - left - px), 1)
  self.message:wrap_text()
  local _, message_height = self.message:get_content_size()
  self:reposition_buttons()
  local body_height =
    math.max(message_height, icon_width > 0 and self.icon:get_height() or 0)
  local height = math.min(
    core.root_view.size.y - py * 4,
    top + body_height + py * 2 + self.buttons_height
  )
  self:set_size(width, math.max(1, height))
  self:reposition_buttons()
  self.message:set_size(
    math.max(1, self.size.x - left - px),
    math.max(1, self.size.y - self.buttons_height - top - py * 2)
  )
end

---We overwrite default draw function to draw the title background.
function MessageBox:draw()
  if not self:is_visible() then return false end

  Widget.super.draw(self)

  self:draw_border()

  if self.background_color then
    self:draw_background(self.background_color)
  else
    self:draw_background(
      self.parent and style.background or style.background2
    )
  end

  if #self.childs > 0 then
    core.push_clip_rect(
      self.position.x,
      self.position.y,
      self.size.x,
      self.size.y
    )
  end

  -- draw the title background
  renderer.draw_rect(
    self.position.x,
    self.position.y,
    self.size.x, self.title:get_height() + style.padding.y,
    style.selection
  )

  for i=#self.childs, 1, -1 do
    self.childs[i]:draw()
  end

  if #self.childs > 0 then
    core.pop_clip_rect()
  end

  self:draw_scrollbar()

  return true
end

---Wrapper to easily show a message box.
---@param title string | widget.styledtext
---@param message string | widget.styledtext
---@param icon widget.messagebox.icontype
---@param icon_color? renderer.color
---@param on_close? widget.messagebox.onclosehandler
---@param buttons? widget.messagebox.buttonstype
---@param owner? core.view Originating view; shares its floating lifetime and stacking
function MessageBox.alert(title, message, icon, icon_color, on_close, buttons, owner)
  buttons = buttons or MessageBox.BUTTONS_OK
  ---@type widget.messagebox
  local msgbox = MessageBox(nil, title, message, icon, icon_color)
  msgbox:set_floating(true, { owner = owner })
  if buttons == MessageBox.BUTTONS_OK_CANCEL then
    msgbox:add_button("Ok")
    msgbox:add_button("Cancel")
  elseif buttons == MessageBox.BUTTONS_YES_NO then
    msgbox:add_button("Yes")
    msgbox:add_button("No")
  elseif buttons == MessageBox.BUTTONS_YES_NO_CANCEL then
    msgbox:add_button("Yes")
    msgbox:add_button("No")
    msgbox:add_button("Cancel")
  else
    msgbox:add_button("Ok")
  end

  local msgbox_on_close = msgbox.on_close
  msgbox.on_close = function(self, button_id, button)
    if on_close then
      on_close(self, button_id, button)
    end
    msgbox_on_close(self, button_id, button)
    self:destroy()
  end
  msgbox:show()
end

---Wrapper to easily show a info message box.
---@param title string | widget.styledtext
---@param message string | widget.styledtext
---@param on_close? widget.messagebox.onclosehandler
---@param buttons? widget.messagebox.buttonstype
---@param owner? core.view Originating view; shares its floating lifetime and stacking
function MessageBox.info(title, message, on_close, buttons, owner)
  MessageBox.alert(title, message, MessageBox.ICON_INFO, nil, on_close, buttons, owner)
end

---Wrapper to easily show a warning message box.
---@param title string | widget.styledtext
---@param message string | widget.styledtext
---@param on_close? widget.messagebox.onclosehandler
---@param buttons? widget.messagebox.buttonstype
---@param owner? core.view Originating view; shares its floating lifetime and stacking
function MessageBox.warning(title, message, on_close, buttons, owner)
  MessageBox.alert(title, message, MessageBox.ICON_WARNING, nil, on_close, buttons, owner)
end

---Wrapper to easily show an error message box.
---@param title string | widget.styledtext
---@param message string | widget.styledtext
---@param on_close? widget.messagebox.onclosehandler
---@param buttons? widget.messagebox.buttonstype
---@param owner? core.view Originating view; shares its floating lifetime and stacking
function MessageBox.error(title, message, on_close, buttons, owner)
  MessageBox.alert(title, message, MessageBox.ICON_ERROR, nil, on_close, buttons, owner)
end


return MessageBox
