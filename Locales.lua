-- Localization. Keys are the English texts; missing translations fall back to the key.

local _, ns = ...

local L = setmetatable({}, {
	__index = function(_, key)
		return key
	end,
})
ns.L = L

L.HELP = "Pick a helpful spell for friends and a harmful one for enemies, or just one of them: the addon writes a regular macro. "
	.. "Drag its icon to an action bar. The unit under the mouse is the target, unit frames included."

if GetLocale() ~= "ruRU" then
	return
end

local R = {
	HELP = "Выберите помогающее заклинание для союзников и атакующее для врагов, можно только одно из них — аддон создаст обычный макрос. "
		.. "Перетащите его иконку на панель команд. Цель — тот, кто под мышкой, в том числе на рамках юнитов.",
	["%s (\"%s\")"] = "%s («%s»)",
	["%s: %s runs \"%s\" instead of the macro, so the spell for that key is not cast. The addon's settings (/dmo) can free it."] =
		"%s: сочетание %s выполняет «%s», а не макрос, поэтому заклинание для этой клавиши не колдуется. Освободить его можно в настройках аддона (/dmo).",
	["(not installed)"] = "(не установлен)",
	["Alt is also the game's self-cast key by default: with it held, a cast without a unit may go to you."] =
		"Alt в игре по умолчанию ещё и клавиша применения на себя: с ним заклинание без цели может уйти на вас.",
	["Cast instead of the one above: another spell or another rank. %s with the key of the macro must not be bound to anything else: the addon tells you when it is."] =
		"Колдуется вместо заклинания выше: другое заклинание или другой ранг. Сочетание %s с клавишей макроса не должно быть занято другим действием: если занято, аддон об этом скажет.",
	["Changes made in combat are written after combat."] = "Изменения, сделанные в бою, запишутся после боя.",
	["Click: settings"] = "Клик: настройки",
	["Commands:"] = "Команды:",
	["Delete %s from the list?"] = "Удалить %s из списка?",
	["Delete the macro %s? It disappears from your macros and action bars."] = "Удалить макрос %s? Он пропадёт из списка макросов и с панелей.",
	["Delete"] = "Удалить",
	["Drag a spell from the spellbook here. Right click: clear."] = "Перетащите сюда заклинание из книги. Правый клик — очистить.",
	["Drag this icon to an action bar. The macro is also in the game's macro window (/macro)."] =
		"Перетащите эту иконку на панель команд. Макрос также есть в окне макросов игры (/macro).",
	["Edit the macro by hand"] = "Править макрос вручную",
	["EllesmereUI is not installed."] = "EllesmereUI не установлен.",
	["Enemy"] = "Враг",
	["Shared window"] = "Общее окно",
	["Free the keys"] = "Освободить",
	["Freed: %s."] = "Освобождено: %s.",
	["Friend"] = "Союзник",
	["Harmful spell: enemy under the mouse"] = "Атакующее заклинание — враг под мышкой",
	["Helpful spell while %s is held"] = "Помогающее заклинание при зажатом %s",
	["Helpful spell: friend under the mouse"] = "Помогающее заклинание — союзник под мышкой",
	["Key bindings cannot be changed in combat."] = "В бою назначения клавиш менять нельзя.",
	["Macro name"] = "Название макроса",
	["Macros"] = "Макросы",
	["Macros cannot be changed in combat."] = "В бою макросы менять нельзя.",
	["Macros that cast on the unit under the mouse, written for you."] = "Макросы, которые колдуют в того, кто под мышкой, — без ручного набора.",
	["Mouseover macros"] = "Макросы по маусоверу",
	["New macro"] = "Новый макрос",
	["No free macro slot there."] = "Там нет свободного места для макроса.",
	["No macros yet. Open the settings with /dmo."] = "Макросов пока нет. Настройки: /dmo.",
	["No macros yet: press \"New macro\"."] = "Макросов пока нет: нажмите «Новый макрос».",
	["Nobody suitable under the mouse: cast on the target"] = "Под мышкой никого подходящего — колдовать на цель",
	["Open settings"] = "Открыть настройки",
	["Otherwise the helpful spell on yourself"] = "Иначе помогающее — на себя",
	["Pick a spell from your spellbook. Or just type in the box: the list shows the matching spells."] =
		"Выбрать заклинание из книги. Можно и просто печатать в поле: список покажет подходящие заклинания.",
	["Pick up the macro"] = "Взять макрос",
	["Rank to cast"] = "Какой ранг колдовать",
	["Settings look"] = "Стиль настроек",
	["Show them here"] = "Показывать здесь",
	["Skip dead units (turn off for resurrection)"] = "Пропускать мёртвых (выключите для воскрешения)",
	["Stored in"] = "Где хранить",
	["Taken: %s."] = "Занято: %s.",
	["The addon was updated while the game was running. Restart the game to finish: /reload does not load new files."] =
		"Аддон обновился, пока игра была запущена. Перезапустите игру: /reload не загружает новые файлы.",
	["The game runs that instead of the macro."] = "Игра выполняет это вместо макроса.",
	["The highest one follows you as you learn new ranks; a rank chosen here stays."] =
		"Высший меняется сам, когда вы учите новые ранги; выбранный здесь ранг остаётся.",
	["The settings have the %s look and open in a place of their own: /dmo."] = "Настройки в стиле «%s» открываются в своём окне: /dmo.",
	["There is already a macro named %s."] = "Макрос с названием %s уже есть.",
	["Too long: a game macro holds 255 bytes. Take out a spell or a fallback, or shorten the macro by hand."] =
		"Слишком длинный: в макрос игры входит 255 байт. Уберите заклинание или запасной вариант либо сократите макрос вручную.",
	["Unbind %s? With the key of the macro they will then reach the macro. You can bind them again in the game's key bindings."] =
		"Снять назначения %s? Тогда вместе с клавишей макроса эти сочетания будут нажимать макрос. Вернуть их можно в назначении клавиш игры.",
	["Unknown spell: %s"] = "Неизвестное заклинание: %s",
	["character macros"] = "макросы персонажа",
	["choose the look of the settings"] = "выбрать стиль настроек",
	["deleted from your macros"] = "удалён из списка макросов",
	["error, please report it:"] = "ошибка, сообщите о ней:",
	["general macros"] = "общие макросы",
	["highest"] = "высший",
	["in your macros: drag it to a bar"] = "готов — перетащите на панель",
	["macro is too long"] = "слишком длинный макрос",
	["no free macro slot"] = "нет места для макроса",
	["no spells"] = "нет заклинаний",
	["not created yet"] = "ещё не создан",
	["not in your spellbook"] = "нет в книге заклинаний",
	["open settings"] = "открыть настройки",
	["own macro"] = "свой макрос",
	["show the macros in chat"] = "показать макросы в чате",
}

for key, value in pairs(R) do
	L[key] = value
end
