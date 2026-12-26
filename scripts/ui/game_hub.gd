extends Node
var ui: CanvasLayer
var bg: ColorRect
var center: CenterContainer
var panel: VBoxContainer
var world: Variant
var overlay: Control
var fps_label: Label
var fps_update_timer := 0.0
var joystick_inner: ColorRect
var shop_search_query := ""
var shop_sort_mode := "default"

func _ready() -> void:
 ui = CanvasLayer.new()
 add_child(ui)
 bg = ColorRect.new()
 bg.color = Color(0.018,0.027,0.05)
 bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 ui.add_child(bg)
 center = CenterContainer.new()
 center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 ui.add_child(center)
 panel = VBoxContainer.new()
 panel.custom_minimum_size = Vector2(320,0)
 panel.add_theme_constant_override("separation",8)
 var menu_scroll := ScrollContainer.new()
 menu_scroll.custom_minimum_size = Vector2(340,660)
 menu_scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
 center.add_child(menu_scroll)
 menu_scroll.add_child(panel)
 show_home()

func _process(delta: float) -> void:
 if is_instance_valid(fps_label):
  fps_update_timer += delta
  if fps_update_timer >= 0.25:
   fps_update_timer = 0.0
   fps_label.text = "FPS: %d" % Engine.get_frames_per_second()
 if is_instance_valid(joystick_inner) and is_instance_valid(world):
  joystick_inner.position = _joystick_inner_position(world.move_axis)

func _joystick_inner_position(axis: Vector2) -> Vector2:
 return Vector2(277,-108) + axis.limit_length(1.0) * 32.0

func clear_panel() -> void:
 for child in panel.get_children(): child.queue_free()

func header(title: String, subtitle: String) -> void:
 clear_panel()
 var h := Label.new()
 h.text = title
 h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 h.add_theme_font_size_override("font_size",27)
 h.add_theme_color_override("font_color",Color(0.3,0.88,1))
 panel.add_child(h)
 var s := Label.new()
 s.text = subtitle
 s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 panel.add_child(s)

func button(label: String, callback: Callable) -> void:
 var b := Button.new()
 b.text = label
 b.custom_minimum_size = Vector2(310,44)
 b.pressed.connect(callback)
 panel.add_child(b)

func show_home() -> void:
 header("PC BUILD SIMULATOR","3D-мастерская • сборка • карьера")
 var active_build: Variant = SaveManager.data.get("active_build",{})
 if active_build is Dictionary and not active_build.is_empty():
  var saved_mode := str(SaveManager.data.get("active_mode","free")).to_upper()
  button("ПРОДОЛЖИТЬ СБОРКУ • " + saved_mode,continue_workshop)
 button("КАРЬЕРА",show_career)
 button("СВОБОДНАЯ СБОРКА",func(): start_workshop("free"))
 button("ЗАКАЗЫ КЛИЕНТОВ",show_orders)
 button("ТЕСТ ПРОИЗВОДИТЕЛЬНОСТИ",show_benchmark)
 button("ПЕСОЧНИЦА — БЕЗ ЛИМИТА",func(): start_workshop("sandbox"))
 button("МАГАЗИН КОМПЛЕКТУЮЩИХ",show_shop)
 button("ИНВЕНТАРЬ",show_inventory)
 button("МОИ СОБРАННЫЕ ПК",show_saved_builds)
 button("НАСТРОЙКИ",show_settings)
 var footer := Label.new()
 footer.text = "Уровень %d  •  €%d" % [SaveManager.data.level,SaveManager.data.money]
 footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 panel.add_child(footer)

func show_career() -> void:
 SaveManager.data.career_started = true
 SaveManager.save_game()
 header("КАРЬЕРА","Развивай мастерскую и выполняй заказы.")
 var info := Label.new()
 var review_count: int = int(SaveManager.data.get("customer_rating_count",0))
 var average_rating: String = "%.1f / 5" % (float(SaveManager.data.get("customer_rating_total",0)) / float(review_count)) if review_count > 0 else "Пока нет"
 var current_level: int = int(SaveManager.data.level)
 var xp_required: int = current_level * 500
 var next_unlock: int = Catalog.next_unlock_level(current_level)
 var unlock_text: String = "Весь ассортимент открыт" if next_unlock == 0 else "Следующие товары откроются на уровне %d" % next_unlock
 info.text = "Уровень: %d\nОпыт: %d / %d\nЗаказов выполнено: %d\nРепутация мастерской: %d ★\nОценка клиентов: %s (%d отзывов)\nПятизвёздочных заказов: %d\nДостижения: %d / %d • Бонусы €%d\nОткрыто товаров: %d / %d\nНаграды за уровни: €%d\n%s\nБаланс: €%d" % [current_level,int(SaveManager.data.experience),xp_required,SaveManager.data.completed_orders,int(SaveManager.data.get("reputation",0)),average_rating,review_count,int(SaveManager.data.get("five_star_orders",0)),SaveManager.data.get("unlocked_achievements",[]).size(),SaveManager.CAREER_ACHIEVEMENTS.size(),int(SaveManager.data.get("achievement_rewards_earned",0)),Catalog.unlocked_item_count(current_level),Catalog.all_items().size(),int(SaveManager.data.get("career_rewards_earned",0)),unlock_text,SaveManager.data.money]
 if review_count > 0:
  info.text += "\nПоследний отзыв (%d/5): %s" % [int(SaveManager.data.get("last_customer_rating",0)),str(SaveManager.data.get("last_customer_review",""))]
 info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 panel.add_child(info)
 button("РАБОЧИЙ ДЕНЬ / ЗАКАЗЫ",show_orders)
 button("МОЯ МАСТЕРСКАЯ",func(): start_workshop("career"))
 button("УЛУЧШИТЬ МАСТЕРСКУЮ",upgrade_workshop)
 button("ДОСТИЖЕНИЯ",show_achievements)
 button("НАЗАД",show_home)

func show_achievements() -> void:
 header("ДОСТИЖЕНИЯ","Карьерные цели и денежные награды")
 var scroll := ScrollContainer.new()
 scroll.custom_minimum_size = Vector2(320,390)
 panel.add_child(scroll)
 var list := VBoxContainer.new()
 list.add_theme_constant_override("separation",8)
 scroll.add_child(list)
 var unlocked_ids: Array = SaveManager.data.get("unlocked_achievements",[])
 for achievement in SaveManager.CAREER_ACHIEVEMENTS:
  var achievement_id := str(achievement.get("id",""))
  var stat_name := str(achievement.get("stat",""))
  var current: int = int(SaveManager.data.get(stat_name,0))
  var target: int = int(achievement.get("target",1))
  var reward: int = int(achievement.get("reward",0))
  var is_unlocked: bool = unlocked_ids.has(achievement_id)
  var item := Label.new()
  var state_text := "ВЫПОЛНЕНО" if is_unlocked else "%d / %d" % [mini(current,target),target]
  item.text = "%s %s\n%s\n%s • Награда €%d" % ["🏆" if is_unlocked else "🔒",str(achievement.get("title","")),str(achievement.get("description","")),state_text,reward]
  item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
  list.add_child(item)
 button("НАЗАД В КАРЬЕРУ",show_career)

func show_orders() -> void:
 var order := GameState.generate_order()
 header("ЗАКАЗ КЛИЕНТА",str(order.client) + " • " + str(order.title))
 var info := Label.new()
 if str(order.get("type","build")) == "maintenance":
  info.text = "%s\n\nЖалоба клиента: «%s»\n\nСложность: %s\nКонфигурация: %s\nНаграда: €%d\nТип: обслуживание готового компьютера\n\nТребование: %s" % [str(order.get("description","")),str(order.get("customer_symptom","")),str(order.get("severity_label","СТАНДАРТНАЯ")),str(order.get("hardware_profile_label","Intel • DDR4")),int(order.get("reward",0)),str(order.get("task","")).to_upper()]
 else:
  var requirement_lines := GameState.order_thermal_requirements(order)
  requirement_lines.append_array(GameState.order_frame_rate_requirements(order))
  var requirement_text := "" if requirement_lines.is_empty() else "\nДополнительные требования: " + " • ".join(requirement_lines)
  info.text = "Бюджет: €%d\nНаграда: €%d\nМин. балл: %d\nПрофиль тестирования: %s%s\nСлоты: %s" % [order.budget,order.reward,order.minimum_score,GameState.order_benchmark_profile_label(order),requirement_text,", ".join(order.required)]
 info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 panel.add_child(info)
 if str(order.get("type","build")) == "maintenance":
  button("ПРИНЯТЬ ЗАКАЗ НА ОБСЛУЖИВАНИЕ",accept_active_order)
 else:
  button("ПРИНЯТЬ И СОБРАТЬ ПК",accept_active_order)
 button("ДРУГОЙ ЗАКАЗ",show_orders)
 button("НАЗАД",show_home)

func accept_active_order() -> void:
 if str(GameState.active_order.get("type","build")) == "maintenance":
  GameState.prepare_maintenance_build()
  start_workshop("orders",true)
 else:
  var accepted_order: Dictionary = GameState.active_order.duplicate(true)
  GameState.prepare_build_order(accepted_order)
  start_workshop("orders",true)

func show_benchmark(profile: String = "balanced") -> void:
 var r := Benchmark.run_benchmark(GameState.current_build,profile)
 header("ТЕСТ ПРОИЗВОДИТЕЛЬНОСТИ","Профиль: %s • Расчётная нагрузка CPU/GPU" % r.profile_name)
 var info := Label.new()
 info.text = "Общий балл: %d (%s)\nИгры: %d\nРабота: %d\nFPS: %d / %d / %d (1080p / 1440p / 4K)\nНагрузка CPU/GPU: %d%% / %d%%\nПотребление компонентов: %d Вт\nИз розетки: %d Вт • БП: %.0f%% нагрузки\nЭлектроэнергия: ~€%.2f / мес. (4 ч/день, €0.35/кВт·ч)\nТемпературы: CPU %d°C • GPU %d°C\nНакопители: %d ГБ • чтение/запись до %d/%d МБ/с (%d шт.)\n*Расчётная игровая оценка" % [r.overall,r.grade,r.gaming,r.productivity,r.estimated_fps_1080p,r.estimated_fps_1440p,r.estimated_fps_4k,r.cpu_load_percent,r.gpu_load_percent,r.estimated_power_watts,r.wall_power_watts,r.psu_load_percent,r.monthly_energy_cost,r.estimated_cpu_temp,r.estimated_gpu_temp,r.storage_capacity_gb,r.storage_read_mbps,r.storage_write_mbps,r.storage_devices]
 info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 panel.add_child(info)
 button("ИГРОВОЙ ПРОФИЛЬ",func(): show_benchmark("gaming"))
 button("РЕНДЕРИНГ / РАБОЧИЕ ЗАДАЧИ",func(): show_benchmark("render"))
 button("СТРЕСС-ТЕСТ CPU + GPU",func(): show_benchmark("stress"))
 button("СБАЛАНСИРОВАННЫЙ ТЕСТ",func(): show_benchmark("balanced"))
 button("РАЗГОН CPU / GPU",show_overclock)
 button("ОТКРЫТЬ МАСТЕРСКУЮ",func(): start_workshop("benchmark",true))
 button("НАЗАД",show_home)

func show_overclock() -> void:
 var tuning: Dictionary = GameState.current_build.get("overclock",{"cpu":0.0,"gpu":0.0})
 var cpu: Dictionary = GameState.current_build.get("cpu",{})
 var gpu: Dictionary = GameState.current_build.get("gpu",{})
 var motherboard: Dictionary = GameState.current_build.get("motherboard",{})
 var motherboard_id: String = str(motherboard.get("id","")).to_lower()
 var cpu_brand: String = str(cpu.get("brand","")).to_lower()
 var cpu_supported: bool = not cpu.is_empty() and (cpu_brand.contains("amd") or motherboard_id.contains("mb_z") or motherboard_id.contains("mb_x"))
 var gpu_supported: bool = not gpu.is_empty()
 header("РАЗГОН И СТРЕСС-ТЕСТ","Повышай частоты постепенно. Слишком высокий разгон снижает стабильность.")
 var cpu_value := clampf(float(tuning.get("cpu",0.0)),0.0,15.0) if cpu_supported else 0.0
 var gpu_value := clampf(float(tuning.get("gpu",0.0)),0.0,20.0) if gpu_supported else 0.0
 var cpu_label := Label.new()
 cpu_label.text = "РАЗГОН CPU: %.0f%% %s" % [cpu_value,"" if cpu_supported else "• НЕДОСТУПЕН ДЛЯ ЭТОЙ ПЛАТЫ/CPU"]
 cpu_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 panel.add_child(cpu_label)
 var cpu_slider := HSlider.new()
 cpu_slider.min_value = 0.0
 cpu_slider.max_value = 15.0
 cpu_slider.step = 1.0
 cpu_slider.value = cpu_value
 if not cpu_supported:
  cpu_slider.mouse_filter = Control.MOUSE_FILTER_IGNORE
  cpu_slider.focus_mode = Control.FOCUS_NONE
 panel.add_child(cpu_slider)
 var gpu_label := Label.new()
 gpu_label.text = "РАЗГОН GPU: %.0f%% %s" % [gpu_value,"" if gpu_supported else "• ВИДЕОКАРТА НЕ УСТАНОВЛЕНА"]
 gpu_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 panel.add_child(gpu_label)
 var gpu_slider := HSlider.new()
 gpu_slider.min_value = 0.0
 gpu_slider.max_value = 20.0
 gpu_slider.step = 1.0
 gpu_slider.value = gpu_value
 if not gpu_supported:
  gpu_slider.mouse_filter = Control.MOUSE_FILTER_IGNORE
  gpu_slider.focus_mode = Control.FOCUS_NONE
 panel.add_child(gpu_slider)
 var estimate := Label.new()
 estimate.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 panel.add_child(estimate)
 var refresh_estimate := func() -> void:
  GameState.current_build["overclock"] = {"cpu":cpu_slider.value,"gpu":gpu_slider.value}
  var result: Dictionary = Benchmark.run_benchmark(GameState.current_build)
  cpu_label.text = "РАЗГОН CPU: %.0f%%" % cpu_slider.value if cpu_supported else "РАЗГОН CPU: НЕДОСТУПЕН"
  gpu_label.text = "РАЗГОН GPU: %.0f%%" % gpu_slider.value if gpu_supported else "РАЗГОН GPU: НЕТ ВИДЕОКАРТЫ"
  estimate.text = "%s\nПроизводительность: %d • Игры: %d\nТемпературы: CPU %d°C / GPU %d°C\nПотребление: %d Вт • Из розетки: %d Вт" % [str(result.overclock_stability),result.overall,result.gaming,result.estimated_cpu_temp,result.estimated_gpu_temp,result.estimated_power_watts,result.wall_power_watts]
 cpu_slider.value_changed.connect(func(_value: float): refresh_estimate.call())
 gpu_slider.value_changed.connect(func(_value: float): refresh_estimate.call())
 refresh_estimate.call()
 button("СБРОСИТЬ РАЗГОН",func():
  cpu_slider.value = 0.0
  gpu_slider.value = 0.0
  refresh_estimate.call()
 )
 button("ЗАПУСТИТЬ СТРЕСС-ТЕСТ",func():
  refresh_estimate.call()
  var result: Dictionary = Benchmark.run_benchmark(GameState.current_build)
  header("РЕЗУЛЬТАТ СТРЕСС-ТЕСТА",str(result.overclock_stability))
  var report := Label.new()
  report.text = "CPU: %.0f%% • GPU: %.0f%%\nОбщий балл: %d\nТемпературы: CPU %d°C / GPU %d°C\n%s" % [result.cpu_overclock_percent,result.gpu_overclock_percent,result.overall,result.estimated_cpu_temp,result.estimated_gpu_temp,"\n".join(result.fault_details)]
  report.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
  panel.add_child(report)
  button("ИЗМЕНИТЬ РАЗГОН",show_overclock)
  button("К БЕНЧМАРКУ",show_benchmark)
 )
 button("НАЗАД",show_benchmark)

func show_shop(category: String = "all") -> void:
 var shop_items: Array = Catalog.search_items(shop_search_query,category,shop_sort_mode)
 var sort_labels := {"default":"ПО КАТАЛОГУ","price_asc":"ЦЕНА ↑","price_desc":"ЦЕНА ↓","performance_desc":"ПРОИЗВОДИТЕЛЬНОСТЬ"}
 header("МАГАЗИН","Найдено: %d • Баланс: %s • Открыто: %d/%d • Уровень %d" % [shop_items.size(),("∞" if GameState.current_mode == "sandbox" else "€%d" % SaveManager.data.money),Catalog.all_items().size() if GameState.current_mode == "sandbox" else Catalog.unlocked_item_count(int(SaveManager.data.level)),Catalog.all_items().size(),int(SaveManager.data.level)])
 var search_row := HBoxContainer.new()
 search_row.add_theme_constant_override("separation",4)
 panel.add_child(search_row)
 var search_input := LineEdit.new()
 search_input.text = shop_search_query
 search_input.placeholder_text = "Название, бренд или модель"
 search_input.custom_minimum_size = Vector2(220,36)
 search_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 search_row.add_child(search_input)
 var search_button := Button.new()
 search_button.text = "НАЙТИ"
 search_button.custom_minimum_size = Vector2(76,36)
 search_button.pressed.connect(func():
  shop_search_query = search_input.text.strip_edges()
  show_shop(category)
 )
 search_row.add_child(search_button)
 button("СОРТИРОВКА: " + str(sort_labels.get(shop_sort_mode,"ПО КАТАЛОГУ")),func(): cycle_shop_sort(category))
 if not shop_search_query.is_empty():
  button("СБРОСИТЬ ПОИСК",func():
   shop_search_query = ""
   show_shop(category)
  )
 var filters := HFlowContainer.new()
 filters.add_theme_constant_override("h_separation",4)
 filters.add_theme_constant_override("v_separation",4)
 panel.add_child(filters)
 var names := {"all":"ВСЕ","cpu":"CPU","motherboard":"ПЛАТЫ","gpu":"GPU","ram":"RAM","storage":"SSD / HDD","psu":"БП","case":"КОРПУСА","cooler":"ОХЛАЖДЕНИЕ","fan":"ВЕНТИЛЯТОРЫ","monitor":"МОНИТОРЫ","keyboard":"КЛАВИАТУРЫ","mouse":"МЫШИ","furniture":"МЕБЕЛЬ"}
 for key in names:
  var filter_button := Button.new()
  filter_button.text = names[key]
  filter_button.custom_minimum_size = Vector2(88,34)
  filter_button.pressed.connect(func(): show_shop(key))
  filters.add_child(filter_button)
 var scroll := ScrollContainer.new()
 scroll.custom_minimum_size = Vector2(320,270)
 panel.add_child(scroll)
 var list := VBoxContainer.new()
 scroll.add_child(list)
 for item in shop_items:
  var b := Button.new()
  var required_level: int = Catalog.required_level(item)
  var locked: bool = GameState.current_mode != "sandbox" and int(SaveManager.data.get("level",1)) < required_level
  b.text = ("%s — 🔒 УРОВЕНЬ %d" % [item.name,required_level]) if locked else "%s — €%d" % [item.name,item.price]
  b.tooltip_text = Catalog.item_summary(item)
  b.custom_minimum_size = Vector2(295,42)
  b.disabled = locked
  b.pressed.connect(func(): show_item_details(item,category))
  list.add_child(b)
 if shop_items.is_empty():
  var empty_label := Label.new()
  empty_label.text = "Ничего не найдено. Измени запрос или сбрось фильтр."
  empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
  list.add_child(empty_label)
 button("НАЗАД",show_home)

func cycle_shop_sort(category: String) -> void:
 var modes := ["default","price_asc","price_desc","performance_desc"]
 var current_index := modes.find(shop_sort_mode)
 shop_sort_mode = modes[(current_index + 1) % modes.size()] if current_index >= 0 else "default"
 show_shop(category)

func show_item_details(item: Dictionary, category: String) -> void:
 header("ПРЕДПРОСМОТР КОМПЛЕКТУЮЩЕЙ",str(item.get("name","Неизвестный товар")))
 var details := Label.new()
 details.text = "Категория: %s\n%s\nЦена: €%d\nТребуемый уровень: %d" % [str(item.get("category","")),Catalog.item_summary(item),int(item.get("price",0)),Catalog.required_level(item)]
 details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 panel.add_child(details)
 var preview: Dictionary = Compatibility.preview_item(GameState.current_build,item)
 var compatibility_label := Label.new()
 compatibility_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 if bool(preview.get("applicable",false)):
  compatibility_label.text = "ПРОВЕРКА ТЕКУЩЕЙ СБОРКИ: " + ("СОВМЕСТИМО" if bool(preview.get("compatible",false)) else "ЕСТЬ КОНФЛИКТЫ")
  var preview_errors: Array = preview.get("errors",[])
  var preview_warnings: Array = preview.get("warnings",[])
  for error_text in preview_errors.slice(0,5):
   compatibility_label.text += "\n• " + str(error_text)
  for warning_text in preview_warnings.slice(0,3):
   compatibility_label.text += "\n⚠ " + str(warning_text)
 else:
  compatibility_label.text = "Периферия или мебель: проверка совместимости с комплектующими ПК не требуется."
 panel.add_child(compatibility_label)
 var purchase_label := "ПОЛУЧИТЬ В ПЕСОЧНИЦЕ" if GameState.current_mode == "sandbox" else "КУПИТЬ • €%d" % int(item.get("price",0))
 button(purchase_label,func(): buy_item(item))
 button("НАЗАД В МАГАЗИН",func(): show_shop(category))

func buy_item(item: Dictionary) -> void:
 var required_level: int = Catalog.required_level(item)
 if GameState.current_mode != "sandbox" and int(SaveManager.data.get("level",1)) < required_level:
  header("КОМПЛЕКТУЮЩАЯ ЗАБЛОКИРОВАНА","Для покупки нужен уровень %d. Выполняй заказы, чтобы получить опыт." % required_level)
  button("НАЗАД В МАГАЗИН",show_shop)
  button("В МЕНЮ",show_home)
  return
 if GameState.current_mode != "sandbox" and not SaveManager.spend_money(int(item.price)):
  header("НЕ ХВАТАЕТ ДЕНЕГ","Нужно €%d, есть €%d" % [item.price,SaveManager.data.money])
  button("В МАГАЗИН",show_shop)
  button("В МЕНЮ",show_home)
  return
 SaveManager.data.inventory.append(item.id)
 SaveManager.save_game()
 header("ПОКУПКА УСПЕШНА",str(item.name) + " добавлен в инвентарь.")
 button("ПРОДОЛЖИТЬ",show_shop)
 button("В МЕНЮ",show_home)

func show_inventory() -> void:
 header("ИНВЕНТАРЬ","Купленные комплектующие")
 if SaveManager.data.inventory.is_empty():
  var empty := Label.new()
  empty.text = "Пока пусто. Открой магазин."
  empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
  panel.add_child(empty)
 else:
  var scroll := ScrollContainer.new()
  scroll.custom_minimum_size = Vector2(310,300)
  panel.add_child(scroll)
  var list := VBoxContainer.new()
  scroll.add_child(list)
  for id in SaveManager.data.inventory:
   var label := Label.new()
   label.text = str(Catalog.get_item(str(id)).get("name",id))
   list.add_child(label)
 button("В МЕНЮ",show_home)

func show_settings() -> void:
 header("НАСТРОЙКИ","Графика, управление и интерфейс")
 var current_quality := str(SaveManager.data.settings.get("quality","medium"))
 for quality in ["low","medium","high","ultra"]:
  var selected_mark := " ✓" if current_quality == quality else ""
  button("ГРАФИКА: " + quality.to_upper() + selected_mark,func(): set_quality(quality))
 button("ЧУВСТВИТЕЛЬНОСТЬ: %.1f" % float(SaveManager.data.settings.get("sensitivity",1.0)),cycle_sensitivity)
 button("СЧЁТЧИК FPS: " + ("ВКЛ" if bool(SaveManager.data.settings.get("show_fps",false)) else "ВЫКЛ"),toggle_fps)
 button("ЦВЕТ RGB-ПОДСВЕТКИ",cycle_rgb)
 button("НАЗАД",show_home)

func cycle_sensitivity() -> void:
 var current := float(SaveManager.data.settings.get("sensitivity",1.0))
 var next_value := 0.5 if current >= 1.5 else current + 0.5
 SaveManager.data.settings.sensitivity = next_value
 SaveManager.save_game()
 show_settings()

func toggle_fps() -> void:
 SaveManager.data.settings.show_fps = not bool(SaveManager.data.settings.get("show_fps",false))
 SaveManager.save_game()
 show_settings()

func cycle_rgb() -> void:
 var hue := float(SaveManager.data.settings.get("rgb_hue",0.52))
 SaveManager.data.settings.rgb_hue = fposmod(hue + 0.14,1.0)
 SaveManager.save_game()
 show_settings()

func set_quality(value: String) -> void:
 if not ["low","medium","high","ultra"].has(value):
  return
 SaveManager.data.settings.quality = value
 SaveManager.save_game()
 show_settings()

func start_workshop(mode: String, preserve_build := false) -> void:
 GameState.current_mode = mode
 if not preserve_build:
  GameState.new_build()
 bg.visible = false
 center.visible = false
 world = Node3D.new()
 world.set_script(load("res://scripts/workshop/workshop.gd"))
 world.build_changed.connect(_save_active_workshop)
 add_child(world)
 _save_active_workshop()
 overlay = Control.new()
 overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 ui.add_child(overlay)
 if bool(SaveManager.data.settings.get("show_fps",false)):
  fps_label = Label.new()
  fps_label.position = Vector2(-110,18)
  fps_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
  fps_label.add_theme_color_override("font_color",Color(0.3,0.9,1))
  overlay.add_child(fps_label)
 var top := VBoxContainer.new()
 top.position = Vector2(18,18)
 overlay.add_child(top)
 var status := Label.new()
 status.text = ("ПЕСОЧНИЦА • €∞" if mode == "sandbox" else "МАСТЕРСКАЯ • " + mode.to_upper())
 status.add_theme_color_override("font_color",Color(0.3,0.9,1))
 top.add_child(status)
 var message := Label.new()
 message.text = "Слева — движение • справа — обзор"
 message.add_theme_color_override("font_color",Color(0.9,0.95,1))
 top.add_child(message)
 var order_progress: Label
 if mode == "orders" and str(GameState.active_order.get("type","build")) == "maintenance":
  order_progress = Label.new()
  order_progress.text = "Клиент: «" + str(GameState.active_order.get("customer_symptom","")) + "»\n" + GameState.maintenance_task_status(str(GameState.active_order.get("task","")),GameState.current_build)
  order_progress.add_theme_color_override("font_color",Color(0.45,0.9,1))
  order_progress.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
  order_progress.custom_minimum_size = Vector2(280,44)
  top.add_child(order_progress)
 var back := Button.new()
 back.text = "В МЕНЮ"
 back.position = Vector2(18,112)
 back.custom_minimum_size = Vector2(120,42)
 back.pressed.connect(leave_workshop)
 overlay.add_child(back)
 var action_scroll := ScrollContainer.new()
 action_scroll.position = Vector2(18,160)
 action_scroll.size = Vector2(225,152)
 action_scroll.custom_minimum_size = Vector2(225,152)
 overlay.add_child(action_scroll)
 var action_list := VBoxContainer.new()
 action_list.add_theme_constant_override("separation",5)
 action_scroll.add_child(action_list)
 var report := Button.new()
 report.text = "ПРОВЕРИТЬ СБОРКУ"
 report.custom_minimum_size = Vector2(210,42)
 report.pressed.connect(func(): report_build(message))
 action_list.add_child(report)
 if mode == "orders":
  var submit := Button.new()
  submit.text = "СДАТЬ ЗАКАЗ"
  submit.custom_minimum_size = Vector2(210,42)
  submit.pressed.connect(func(): submit_order(message))
  action_list.add_child(submit)
 var save_build := Button.new()
 save_build.text = "СОХРАНИТЬ СБОРКУ"
 save_build.custom_minimum_size = Vector2(210,42)
 save_build.pressed.connect(save_current_build)
 action_list.add_child(save_build)
 var clean_button := Button.new()
 clean_button.text = "ОЧИСТИТЬ ОТ ПЫЛИ (€15)"
 clean_button.custom_minimum_size = Vector2(210,42)
 clean_button.pressed.connect(func(): world.clean_dust())
 action_list.add_child(clean_button)
 var paste_button := Button.new()
 paste_button.text = "ЗАМЕНИТЬ ТЕРМОПАСТУ (€25)"
 paste_button.custom_minimum_size = Vector2(210,42)
 paste_button.pressed.connect(func(): world.replace_thermal_paste())
 action_list.add_child(paste_button)
 var wear_button := Button.new()
 wear_button.text = "ДЛИТЕЛЬНАЯ ЭКСПЛУАТАЦИЯ"
 wear_button.custom_minimum_size = Vector2(210,42)
 wear_button.pressed.connect(func(): world.simulate_usage())
 action_list.add_child(wear_button)
 var repair_button := Button.new()
 repair_button.text = "ДИАГНОСТИКА / РЕМОНТ"
 repair_button.custom_minimum_size = Vector2(210,42)
 repair_button.pressed.connect(func(): _show_repair_menu(message))
 action_list.add_child(repair_button)
 var bios_button := Button.new()
 bios_button.text = "BIOS / POST ДИАГНОСТИКА"
 bios_button.custom_minimum_size = Vector2(210,42)
 bios_button.pressed.connect(_show_bios_popup)
 action_list.add_child(bios_button)
 var cable_button := Button.new()
 cable_button.text = "КАБЕЛЬ-МЕНЕДЖМЕНТ"
 cable_button.custom_minimum_size = Vector2(210,42)
 cable_button.pressed.connect(show_cable_management)
 action_list.add_child(cable_button)
 var action := Button.new()
 action.text = "ВЗЯТЬ / УСТАНОВИТЬ"
 action.custom_minimum_size = Vector2(190,54)
 action.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 action.position = Vector2(-210,-78)
 action.pressed.connect(func(): world.interact())
 overlay.add_child(action)
 var jump_button := Button.new()
 jump_button.text = "ПРЫЖОК"
 jump_button.custom_minimum_size = Vector2(110,48)
 jump_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 jump_button.position = Vector2(-125,-145)
 jump_button.pressed.connect(func(): world.jump())
 overlay.add_child(jump_button)
 var rotate_button := Button.new()
 rotate_button.text = "ПОВЕРНУТЬ 90°"
 rotate_button.custom_minimum_size = Vector2(160,44)
 rotate_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 rotate_button.position = Vector2(-310,-140)
 rotate_button.pressed.connect(func(): world.rotate_held())
 overlay.add_child(rotate_button)
 var joystick_outer := ColorRect.new()
 joystick_outer.color = Color(0.2,0.65,0.9,0.22)
 joystick_outer.size = Vector2(108,108)
 joystick_outer.position = Vector2(245,-140)
 joystick_outer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
 overlay.add_child(joystick_outer)
 joystick_inner = ColorRect.new()
 joystick_inner.color = Color(0.4,0.82,1,0.32)
 joystick_inner.size = Vector2(44,44)
 joystick_inner.position = Vector2(277,-108)
 joystick_inner.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
 overlay.add_child(joystick_inner)
 world.toast.connect(func(msg: String): message.text = msg)
 if not bool(SaveManager.data.get("tutorial_completed",false)):
  show_tutorial(overlay)
 world.build_changed.connect(func():
  status.text = "УСТАНОВЛЕНО: %d деталей" % installed_count()
  if is_instance_valid(order_progress) and str(GameState.active_order.get("type","build")) == "maintenance":
   order_progress.text = "Клиент: «" + str(GameState.active_order.get("customer_symptom","")) + "»\n" + GameState.maintenance_task_status(str(GameState.active_order.get("task","")),GameState.current_build)
 )


func show_cable_management() -> void:
 if not is_instance_valid(world):
  return
 var popup := PopupPanel.new()
 popup.title = "КАБЕЛЬ-МЕНЕДЖМЕНТ"
 var content := VBoxContainer.new()
 content.custom_minimum_size = Vector2(280,255)
 content.add_theme_constant_override("separation",7)
 popup.add_child(content)
 var explanation := Label.new()
 explanation.text = "Выбери, как проложить каждый силовой кабель. Маршруты сохраняются вместе со сборкой."
 explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 content.add_child(explanation)
 var route_labels := {"24pin":"ПИТАНИЕ МАТЕРИНСКОЙ ПЛАТЫ","eps":"ПИТАНИЕ CPU / EPS","pcie":"ПИТАНИЕ ВИДЕОКАРТЫ","sata":"ПИТАНИЕ SATA"}
 var mode_labels := {"direct":"КОРОТКИЙ","clean":"АККУРАТНЫЙ","hidden":"ЗА ПОДДОН"}
 for route_key in ["24pin","eps","pcie","sata"]:
  var route_key_copy: String = str(route_key)
  var route_button := Button.new()
  route_button.custom_minimum_size = Vector2(270,40)
  var update_route_button := func() -> void:
   var routes: Dictionary = world.cable_route_settings()
   route_button.text = "%s: %s" % [route_labels[route_key_copy],str(mode_labels.get(routes.get(route_key_copy,"clean"),"АККУРАТНЫЙ"))]
  update_route_button.call()
  route_button.pressed.connect(func():
   world.cycle_cable_route(route_key_copy)
   update_route_button.call()
  )
  content.add_child(route_button)
 var close_button := Button.new()
 close_button.text = "ГОТОВО"
 close_button.custom_minimum_size = Vector2(270,40)
 close_button.pressed.connect(func(): popup.queue_free())
 content.add_child(close_button)
 add_child(popup)
 popup.popup_centered(Vector2i(320,300))

func show_tutorial(parent: Control) -> void:
 var shade := ColorRect.new()
 shade.color = Color(0.01,0.02,0.04,0.82)
 shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 parent.add_child(shade)
 var center_tutorial := CenterContainer.new()
 center_tutorial.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 parent.add_child(center_tutorial)
 var card := PanelContainer.new()
 card.custom_minimum_size = Vector2(300,0)
 center_tutorial.add_child(card)
 var content := VBoxContainer.new()
 content.add_theme_constant_override("separation",10)
 card.add_child(content)
 var title := Label.new()
 title.text = "БЫСТРОЕ ОБУЧЕНИЕ"
 title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 title.add_theme_font_size_override("font_size",22)
 title.add_theme_color_override("font_color",Color(0.3,0.88,1))
 content.add_child(title)
 var instructions := Label.new()
 instructions.text = "1. Левый джойстик — ходьба.\n2. Проводи пальцем справа — вращай камеру.\n3. Наведи прицел на деталь и нажми «ВЗЯТЬ / УСТАНОВИТЬ».\n4. С деталью в руках нажми эту кнопку у корпуса, чтобы установить её.\n5. Чтобы снять деталь, наведи прицел на установленный компонент и нажми кнопку — он вернётся на стол.\n6. Мебель и периферию можно поворачивать кнопкой «ПОВЕРНУТЬ 90°» в руках.\n7. Проверяй совместимость кнопкой «ПРОВЕРИТЬ СБОРКУ»."
 instructions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 instructions.add_theme_color_override("font_color",Color(0.9,0.94,1))
 content.add_child(instructions)
 var done := Button.new()
 done.text = "ПОНЯТНО — НАЧАТЬ"
 done.custom_minimum_size = Vector2(0,46)
 done.pressed.connect(func():
  SaveManager.data.tutorial_completed = true
  SaveManager.save_game()
  shade.queue_free()
  center_tutorial.queue_free()
 )
 content.add_child(done)

func installed_count() -> int:
 var count := 0
 for value in GameState.current_build.values():
  if value is Dictionary and not value.is_empty():
   count += 1
  elif value is Array:
   count += value.size()
 return count

func _show_repair_menu(message: Label) -> void:
 var popup := PopupPanel.new()
 popup.name = "ComponentRepairMenu"
 overlay.add_child(popup)
 var content := VBoxContainer.new()
 content.custom_minimum_size = Vector2(300,220)
 content.add_theme_constant_override("separation",8)
 popup.add_child(content)
 var title := Label.new()
 title.text = "ДИАГНОСТИКА И РЕМОНТ"
 title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 content.add_child(title)
 var options: Array[Dictionary] = world.get_repair_options()
 if options.is_empty():
  var empty := Label.new()
  empty.text = "Установленные компоненты не найдены."
  content.add_child(empty)
 else:
  for option in options:
   var category := str(option.get("category",""))
   var condition_value := float(option.get("health",100.0))
   var condition := int(round(condition_value))
   var cost := int(option.get("cost",0))
   var row := HBoxContainer.new()
   content.add_child(row)
   var status := Label.new()
   status.text = "%s • %d%%" % [category.to_upper(),condition]
   status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
   row.add_child(status)
   var repair := Button.new()
   repair.text = "РЕМОНТ €%d" % cost if condition_value < 99.99 else "ИСПРАВЕН"
   repair.disabled = condition_value >= 99.99
   repair.pressed.connect(_repair_selected_component.bind(category,popup,message))
   row.add_child(repair)
 var close := Button.new()
 close.text = "ЗАКРЫТЬ"
 close.pressed.connect(func(): popup.queue_free())
 content.add_child(close)
 popup.popup_centered(Vector2i(340,280))

func _show_bios_popup() -> void:
 var result: Dictionary = GameState.post_diagnostics(GameState.current_build)
 var viewport_size := get_viewport().get_visible_rect().size
 var popup_width := maxi(280,mini(440,int(viewport_size.x) - 24))
 var popup_height := maxi(360,mini(560,int(viewport_size.y) - 24))
 var popup_size := Vector2i(popup_width,popup_height)
 var popup := PopupPanel.new()
 popup.name = "BiosPostDiagnostics"
 overlay.add_child(popup)
 var content := VBoxContainer.new()
 content.custom_minimum_size = Vector2(popup_width - 24,popup_height - 24)
 content.add_theme_constant_override("separation",6)
 popup.add_child(content)
 var title := Label.new()
 title.text = "UEFI BIOS • НАСТРОЙКИ И POST"
 title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 content.add_child(title)
 var summary := Label.new()
 summary.text = "POST УСПЕШЕН — система готова к запуску" if bool(result.can_boot) else "POST НЕ ПРОЙДЕН — проверь обязательные компоненты"
 summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 summary.add_theme_color_override("font_color",Color(0.35,0.95,0.65) if bool(result.can_boot) else Color(1.0,0.38,0.35))
 content.add_child(summary)
 var settings := GameState.bios_settings_for(GameState.current_build)
 var settings_scroll := ScrollContainer.new()
 settings_scroll.custom_minimum_size = Vector2(popup_width - 34,145)
 settings_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
 content.add_child(settings_scroll)
 var settings_column := VBoxContainer.new()
 settings_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 settings_column.add_theme_constant_override("separation",4)
 settings_scroll.add_child(settings_column)
 _add_bios_option(settings_column,"Профиль памяти","memory_profile",["auto","jedec","xmp","expo"],["Авто / JEDEC","JEDEC","Intel XMP","AMD EXPO"],str(settings.memory_profile))
 _add_bios_option(settings_column,"Кривая вентиляторов","fan_profile",["quiet","balanced","performance"],["Тихая","Сбалансированная","Производительность"],str(settings.fan_profile))
 _add_bios_option(settings_column,"Приоритет загрузки","boot_device",["auto","nvme","sata"],["Автоматически","NVMe","SATA"],str(settings.boot_device))
 var memory_info := Label.new()
 memory_info.text = "RAM: %d МГц • профиль: %s" % [GameState.bios_effective_memory_speed(GameState.current_build),str(settings.memory_profile).to_upper()]
 memory_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 settings_column.add_child(memory_info)
 var section := Label.new()
 section.text = "POWER-ON SELF TEST"
 section.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 content.add_child(section)
 var scroll := ScrollContainer.new()
 scroll.custom_minimum_size = Vector2(popup_width - 34,maxi(90,popup_height - 300))
 scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
 content.add_child(scroll)
 var rows := VBoxContainer.new()
 rows.add_theme_constant_override("separation",5)
 scroll.add_child(rows)
 for check in result.get("checks",[]):
  var row := Label.new()
  var passed := bool(check.get("passed",false))
  var blocking := bool(check.get("blocking",false))
  var symbol := "✓" if passed else "✕" if blocking else "⚠"
  row.text = "%s %s\n%s" % [symbol,str(check.get("name","")),str(check.get("detail",""))]
  row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
  row.add_theme_color_override("font_color",Color(0.4,0.95,0.65) if passed else Color(1.0,0.48,0.38) if blocking else Color(1.0,0.78,0.35))
  rows.add_child(row)
 var close := Button.new()
 close.text = "ЗАКРЫТЬ"
 close.pressed.connect(func(): popup.queue_free())
 content.add_child(close)
 popup.popup_centered(popup_size)

func _add_bios_option(parent: VBoxContainer,caption: String,setting: String,values: Array[String],labels: Array[String],selected: String) -> void:
 var row := HBoxContainer.new()
 row.add_theme_constant_override("separation",6)
 parent.add_child(row)
 var title := Label.new()
 title.text = caption
 title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 row.add_child(title)
 var option := OptionButton.new()
 option.custom_minimum_size = Vector2(145,34)
 for index in range(values.size()):
  option.add_item(labels[index])
  if values[index] == selected:
   option.select(index)
 option.item_selected.connect(func(index: int):
  if GameState.set_bios_setting(setting,values[index]):
   SaveManager.data.active_build = GameState.current_build.duplicate(true)
   SaveManager.save_game()
   if setting == "memory_profile":
    world.toast.emit("Профиль памяти применён • %d МГц" % GameState.bios_effective_memory_speed(GameState.current_build))
   elif setting == "fan_profile":
    world.toast.emit("Кривая вентиляторов: " + labels[index])
   else:
    world.toast.emit("Приоритет загрузки: " + labels[index])
 )
 row.add_child(option)

func _repair_selected_component(category: String,popup: PopupPanel,message: Label) -> void:
 world.repair_component(category)
 popup.queue_free()
 report_build(message)

func report_build(message: Label) -> void:
 var result := Compatibility.validate(GameState.current_build)
 if result.compatible:
  var thermal := Benchmark.run_benchmark(GameState.current_build)
  message.text = "СОВМЕСТИМО • €%d • НАКОПИТЕЛИ %d ГБ (%d шт.) • ЧТЕНИЕ ДО %d МБ/с • СИСТЕМА %d Вт • ИЗ РОЗЕТКИ %d Вт • БП %.0f%% • €%.2f/мес. • CPU %d°C / GPU %d°C" % [GameState.build_cost(),thermal.storage_capacity_gb,thermal.storage_devices,thermal.storage_read_mbps,thermal.estimated_power_watts,thermal.wall_power_watts,thermal.psu_load_percent,thermal.monthly_energy_cost,thermal.estimated_cpu_temp,thermal.estimated_gpu_temp]
  if float(thermal.dust_level) > 0.0:
   message.text += " • ПЫЛЬ %d%%" % int(thermal.dust_level)
  if float(thermal.paste_quality) < 0.99:
   message.text += " • ТЕРМОПАСТА %d%%" % int(float(thermal.paste_quality) * 100.0)
  if int(thermal.thermal_throttle_percent) > 0:
   message.text += " • ТРОТТЛИНГ %d%%" % int(thermal.thermal_throttle_percent)
  if not thermal.damaged_components.is_empty():
   message.text += " • НЕИСПРАВНОСТЬ: " + ", ".join(thermal.damaged_components)
  if not thermal.fault_details.is_empty():
   message.text += "\nДИАГНОСТИКА: " + " • ".join(thermal.fault_details)
  message.text += " • ЗДОРОВЬЕ CPU/GPU/SSD: %d%%/%d%%/%d%%" % [int(thermal.cpu_health),int(thermal.gpu_health),int(thermal.storage_health)]
  if not result.warnings.is_empty():
   message.text += " • " + "; ".join(result.warnings)
 else:
  message.text = "ПРОВЕРКА: " + "; ".join(result.errors)

func _save_active_workshop() -> void:
 SaveManager.data.active_build = GameState.current_build.duplicate(true)
 SaveManager.data.active_mode = GameState.current_mode
 SaveManager.data.active_order = GameState.active_order.duplicate(true)
 SaveManager.save_game()

func _restore_active_workshop_state() -> String:
 var saved_build: Variant = SaveManager.data.get("active_build",{})
 if not (saved_build is Dictionary) or saved_build.is_empty():
  return ""
 GameState.current_build = saved_build.duplicate(true)
 var saved_order: Variant = SaveManager.data.get("active_order",{})
 GameState.active_order = saved_order.duplicate(true) if saved_order is Dictionary else {}
 var saved_mode := str(SaveManager.data.get("active_mode","free"))
 if saved_mode == "orders" and GameState.active_order.is_empty():
  saved_mode = "free"
 GameState.current_mode = saved_mode
 return saved_mode

func continue_workshop() -> void:
 var saved_mode := _restore_active_workshop_state()
 if saved_mode.is_empty():
  return
 start_workshop(saved_mode,true)

func leave_workshop() -> void:
 _save_active_workshop()
 if is_instance_valid(world): world.queue_free()
 world = null
 if is_instance_valid(overlay): overlay.queue_free()
 fps_label = null
 bg.visible = true
 center.visible = true
 show_home()

func submit_order(message: Label) -> void:
 if str(GameState.active_order.get("type","build")) == "maintenance":
  var task := str(GameState.active_order.get("task",""))
  if not GameState.maintenance_task_complete(task,GameState.current_build):
   message.text = "Заказ не выполнен. Требование: " + str(GameState.active_order.get("description",""))
   return
  var maintenance_base_reward := int(GameState.active_order.get("reward",0))
  var maintenance_benchmark: Dictionary = Benchmark.run_benchmark(GameState.current_build)
  var maintenance_compatibility: Dictionary = Compatibility.validate(GameState.current_build)
  var maintenance_review: Dictionary = GameState.customer_review_for_order(GameState.active_order,GameState.current_build,maintenance_benchmark,maintenance_compatibility)
  var maintenance_bonus: int = int(maintenance_review.get("bonus",0))
  var maintenance_reward: int = maintenance_base_reward + maintenance_bonus
  SaveManager.add_money(maintenance_reward)
  SaveManager.add_experience(160 + int(maintenance_review.rating) * 10)
  SaveManager.data.completed_orders = int(SaveManager.data.completed_orders) + 1
  var maintenance_reputation_gain := GameState.order_reputation_reward(GameState.active_order)
  SaveManager.data.reputation = int(SaveManager.data.get("reputation",0)) + maintenance_reputation_gain
  var maintenance_achievements: Array[Dictionary] = SaveManager.record_customer_review(maintenance_review,true)
  GameState.active_order = {}
  SaveManager.save_game()
  _save_active_workshop()
  message.text = "ЗАКАЗ ВЫПОЛНЕН! %d/5 ★ • +%d ★ РЕПУТАЦИИ • Бонус €%d • Награда €%d\n%s" % [int(maintenance_review.rating),maintenance_reputation_gain,maintenance_bonus,maintenance_reward,str(maintenance_review.review)]
  for achievement in maintenance_achievements:
   message.text += "\n🏆 ДОСТИЖЕНИЕ: %s • +€%d" % [str(achievement.get("title","")),int(achievement.get("reward",0))]
  return
 if not GameState.build_complete_for_order():
  message.text = "В заказе не хватает обязательных компонентов"
  return
 var total_cost := GameState.build_cost()
 if total_cost > int(GameState.active_order.get("budget",0)):
  message.text = "Превышен бюджет заказа: €%d / €%d" % [total_cost,int(GameState.active_order.get("budget",0))]
  return
 var compatibility := Compatibility.validate(GameState.current_build)
 if not compatibility.compatible:
  message.text = "Сборка несовместима: " + "; ".join(compatibility.errors)
  return
 var order_profile := GameState.order_benchmark_profile(GameState.active_order)
 var result := Benchmark.run_benchmark(GameState.current_build,order_profile)
 if int(result.overall) < int(GameState.active_order.get("minimum_score",0)):
  message.text = "Мало производительности: %d / %d" % [result.overall,GameState.active_order.minimum_score]
  return
 var thermal_check: Dictionary = GameState.validate_order_thermals(GameState.active_order,result)
 if not bool(thermal_check.passed):
  message.text = "Не выполнены требования клиента: " + "; ".join(thermal_check.errors)
  return
 var frame_rate_check: Dictionary = GameState.validate_order_frame_rate(GameState.active_order,result)
 if not bool(frame_rate_check.passed):
  message.text = "Не достигнута целевая частота кадров: " + "; ".join(frame_rate_check.errors)
  return
 var build_base_reward := int(GameState.active_order.get("reward",0))
 var build_review: Dictionary = GameState.customer_review_for_order(GameState.active_order,GameState.current_build,result,compatibility)
 var build_bonus: int = int(build_review.get("bonus",0))
 var paid_reward: int = build_base_reward + build_bonus
 SaveManager.add_money(paid_reward)
 SaveManager.add_experience(250 + int(build_review.rating) * 10)
 SaveManager.data.completed_orders = int(SaveManager.data.completed_orders) + 1
 var build_reputation_gain := GameState.order_reputation_reward(GameState.active_order)
 SaveManager.data.reputation = int(SaveManager.data.get("reputation",0)) + build_reputation_gain
 var build_achievements: Array[Dictionary] = SaveManager.record_customer_review(build_review)
 GameState.active_order = {}
 SaveManager.save_game()
 _save_active_workshop()
 message.text = "ЗАКАЗ ВЫПОЛНЕН! %d/5 ★ • +%d ★ РЕПУТАЦИИ • Бонус €%d • Награда €%d\n%s" % [int(build_review.rating),build_reputation_gain,build_bonus,paid_reward,str(build_review.review)]
 for achievement in build_achievements:
  message.text += "\n🏆 ДОСТИЖЕНИЕ: %s • +€%d" % [str(achievement.get("title","")),int(achievement.get("reward",0))]

func save_current_build() -> void:
 var popup := PopupPanel.new()
 popup.title = "СОХРАНИТЬ СБОРКУ"
 var content := VBoxContainer.new()
 content.custom_minimum_size = Vector2(280,125)
 content.add_theme_constant_override("separation",8)
 popup.add_child(content)
 var prompt := Label.new()
 prompt.text = "Название конфигурации:"
 content.add_child(prompt)
 var name_input := LineEdit.new()
 name_input.text = "Сборка %d" % (SaveManager.data.builds.size() + 1)
 name_input.placeholder_text = "Например, 1440p Gaming"
 content.add_child(name_input)
 var actions := HBoxContainer.new()
 content.add_child(actions)
 var save_button := Button.new()
 save_button.text = "СОХРАНИТЬ"
 save_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 save_button.pressed.connect(func():
  var build_name := name_input.text.strip_edges()
  if build_name.is_empty():
   build_name = "Сборка %d" % (SaveManager.data.builds.size() + 1)
  var saved_build: Dictionary = GameState.current_build.duplicate(true)
  saved_build["_meta"] = {"name":build_name,"saved_at":Time.get_datetime_string_from_system()}
  SaveManager.data.builds.append(saved_build)
  SaveManager.save_game()
  popup.queue_free()
 )
 actions.add_child(save_button)
 var cancel_button := Button.new()
 cancel_button.text = "ОТМЕНА"
 cancel_button.pressed.connect(func(): popup.queue_free())
 actions.add_child(cancel_button)
 add_child(popup)
 popup.popup_centered(Vector2i(320,165))

func show_saved_builds() -> void:
 header("МОИ СОБРАННЫЕ ПК","Сохранённых конфигураций: %d" % SaveManager.data.builds.size())
 if SaveManager.data.builds.size() > 1:
  button("СРАВНИТЬ ВСЕ СБОРКИ",show_build_comparison)
 if SaveManager.data.builds.is_empty():
  var empty := Label.new()
  empty.text = "Сохрани сборку в мастерской, чтобы она появилась здесь."
  empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
  panel.add_child(empty)
 else:
  var scroll := ScrollContainer.new()
  scroll.custom_minimum_size = Vector2(310,300)
  panel.add_child(scroll)
  var list := VBoxContainer.new()
  scroll.add_child(list)
  for index in range(SaveManager.data.builds.size()):
   var build: Dictionary = SaveManager.data.builds[index]
   var metadata: Dictionary = build.get("_meta",{})
   var build_name := str(metadata.get("name","Сборка %d" % (index + 1)))
   var count := GameState.installed_component_count(build)
   var benchmark_result: Dictionary = Benchmark.run_benchmark(build)
   var row := HBoxContainer.new()
   row.add_theme_constant_override("separation",6)
   list.add_child(row)
   var b := Button.new()
   b.text = "%s • %d деталей • %d баллов" % [build_name,count,benchmark_result.overall]
   b.custom_minimum_size = Vector2(225,44)
   b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
   b.pressed.connect(func(): load_saved_build(index))
   row.add_child(b)
   var remove := Button.new()
   remove.text = "УДАЛИТЬ"
   remove.custom_minimum_size = Vector2(82,44)
   remove.pressed.connect(func(): delete_saved_build(index))
   row.add_child(remove)
 button("НАЗАД",show_home)

func show_build_comparison() -> void:
 header("СРАВНЕНИЕ СОХРАНЁННЫХ ПК","Сравнение игровых и рабочих показателей")
 var comparisons: Array[Dictionary] = []
 for index in range(SaveManager.data.builds.size()):
  var build: Dictionary = SaveManager.data.builds[index]
  var metadata: Dictionary = build.get("_meta",{})
  var build_name := str(metadata.get("name","Сборка %d" % (index + 1)))
  comparisons.append({"index":index,"name":build_name,"result":Benchmark.run_benchmark(build)})
 comparisons.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
  return int(a.get("result",{}).get("overall",0)) > int(b.get("result",{}).get("overall",0))
 )
 var scroll := ScrollContainer.new()
 scroll.custom_minimum_size = Vector2(310,340)
 panel.add_child(scroll)
 var list := VBoxContainer.new()
 scroll.add_child(list)
 for comparison in comparisons:
  var result: Dictionary = comparison.get("result",{})
  var entry := Label.new()
  entry.text = "%s\nОБЩИЙ %d • ИГРЫ %d • РАБОТА %d\nFPS 1440p/4K: %d/%d • CPU/GPU: %d/%d°C • %d Вт" % [str(comparison.get("name","Сборка")),int(result.get("overall",0)),int(result.get("gaming",0)),int(result.get("productivity",0)),int(result.get("estimated_fps_1440p",0)),int(result.get("estimated_fps_4k",0)),int(result.get("estimated_cpu_temp",0)),int(result.get("estimated_gpu_temp",0)),int(result.get("estimated_power_watts",0))]
  entry.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
  entry.custom_minimum_size = Vector2(290,78)
  list.add_child(entry)
 if not comparisons.is_empty():
  button("ЗАГРУЗИТЬ ЛУЧШУЮ СБОРКУ",func(): load_saved_build(int(comparisons[0].get("index",0))))
 button("НАЗАД",show_saved_builds)

func delete_saved_build(index: int) -> void:
 if index < 0 or index >= SaveManager.data.builds.size():
  show_saved_builds()
  return
 SaveManager.data.builds.remove_at(index)
 SaveManager.save_game()
 show_saved_builds()

func load_saved_build(index: int) -> void:
 if index < 0 or index >= SaveManager.data.builds.size():
  show_saved_builds()
  return
 GameState.current_build = SaveManager.data.builds[index].duplicate(true)
 start_workshop("free",true)

func upgrade_workshop() -> void:
 var level := int(SaveManager.data.get("unlocked_workshop",1))
 if level >= 4:
  header("МАКСИМАЛЬНЫЙ УРОВЕНЬ","Мастерская полностью расширена.")
  button("НАЗАД",show_career)
  return
 var cost := level * 850
 if not SaveManager.spend_money(cost):
  header("НЕ ХВАТАЕТ ДЕНЕГ","Расширение стоит €%d. Баланс: €%d" % [cost,SaveManager.data.money])
  button("В МАГАЗИН",show_shop)
  button("НАЗАД",show_career)
  return
 SaveManager.data.unlocked_workshop = level + 1
 SaveManager.save_game()
 header("МАСТЕРСКАЯ РАСШИРЕНА","Новый уровень: %d. Площадь увеличена." % (level + 1))
 button("ОТКРЫТЬ МАСТЕРСКУЮ",func(): start_workshop("career"))
 button("НАЗАД",show_career)
