extends SceneTree
var total := 0
var tag_count := 0
var assets := 0
var failed := false

func validate(value: bool, where: String):
    if not value:
        push_error(where)
        failed = true

func inspect_atlas(directory: String, filename: String):
    var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(directory.path_join(filename)))
    var image := Image.load_from_file(directory.path_join(info.meta.image))
    validate(not image.is_empty() and image.detect_alpha() == Image.ALPHA_BIT, filename + " alpha")
    var imgtex := ImageTexture.create_from_image(image)
    var frame_data := SpriteFrames.new()
    frame_data.remove_animation("default")
    var png_file := directory.replace("/Sheets/","/PNG/").path_join(info.meta.image)
    var single := Image.load_from_file(png_file)
    var pivot: Dictionary = info.meta.slices[0]["keys"][0].pivot
    var sprite := AnimatedSprite2D.new()
    sprite.centered = false
    sprite.offset = Vector2(-int(pivot.x), -int(pivot.y))
    sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    sprite.sprite_frames = frame_data
    var kw: int = single.get_width()
    var kh: int = single.get_height()
    validate(sprite.offset == Vector2(-kw / 2.0, 4 - kh), filename + " pivot")
    for tag in info.meta.frameTags:
        var key: StringName = tag.name
        frame_data.add_animation(key)
        frame_data.set_animation_speed(key,10.0)
        for i in range(int(tag.from), int(tag.to)+1):
            var rec: Dictionary = info.frames[i]
            var b: Dictionary = rec.frame
            var area := Rect2i(int(b.x), int(b.y),int(b.w),int(b.h))
            validate(area.size == single.get_size(),filename + " dimensions")
            validate(Rect2i(Vector2i.ZERO, image.get_size()).encloses(area), filename + " out of bounds")
            var cell := image.get_region(area)
            validate(cell.get_used_rect().has_area(),filename + " empty frame " + str(i))
            if i == 0:
                validate(single.get_data() == cell.get_data(), filename + " PNG mismatch")
            var tile := AtlasTexture.new()
            tile.atlas=imgtex
            tile.region=Rect2(area)
            tile.filter_clip=true
            frame_data.add_frame(key,tile,float(rec.duration)/100.0)
            var idx: int = i - int(tag.from)
            var duration := frame_data.get_frame_duration(key,idx)
            validate(absf(duration * 100.0 - float(rec.duration)) < 0.01, filename + " timing")
            validate(frame_data.get_frame_texture(key,idx).get_size()==Vector2(area.size),filename+" tile")
            total+=1
        tag_count+=1
        sprite.animation = key
        sprite.frame = frame_data.get_frame_count(key) - 1
        validate(sprite.frame == int(tag.to) - int(tag.from), filename + " animation")
    sprite.free()
    assets+=1
    print(filename,"  ",kw," x ",kh, "  ",frame_data.get_animation_names())

func _initialize():
    var folder := OS.get_cmdline_user_args()[0].replace("\\","/")
    for group in ["Characters","Buildings"]:
        var parent: String = folder.path_join("Sheets").path_join(group)
        for file in DirAccess.get_files_at(parent):
            if file.ends_with(".json"):
                inspect_atlas(parent,file)
    validate(assets == 24 and tag_count == 53 and total == 448, "inventory incomplete")
    print("Godot readback ",assets," atlases, ",tag_count," tags, ",total," cels. OK = ",not failed)
    quit(1 if failed else 0)

