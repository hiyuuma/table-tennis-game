extends SceneTree
var view: SubViewport
var app
func _initialize(): run.call_deferred()
func key(code: Key, receiver: Viewport):
 for pressed in [true,false]:
  var event := InputEventKey.new()
  event.keycode=code
  event.physical_keycode=code
  event.pressed=pressed
  if receiver is PopupMenu: Input.parse_input_event(event)
  else: receiver.push_input(event,true)
  await process_frame
 for i in range(5): await process_frame
func run():
 view=SubViewport.new();view.size=Vector2i(1280,720);view.gui_disable_input=false;root.add_child(view)
 app=load("res://scenes/main.tscn").instantiate();view.add_child(app)
 for i in range(5):await process_frame
 app.navigate("training")
 for i in range(8):await process_frame
 var option: OptionButton=app.content.find_child("Intensity",true,false)
 option.grab_focus()
 await key(KEY_ENTER,view)
 var popup:=option.get_popup()
 print("opened ",popup.visible," selected ",option.selected," focused ",popup.get_focused_item()," draft ",app.training_draft.intensity)
 await key(KEY_DOWN,popup)
 print("down focused ",popup.get_focused_item())
 await key(KEY_ENTER,popup)
 print("after selected draft ",app.training_draft.intensity," popup valid ",is_instance_valid(popup))
 quit()
