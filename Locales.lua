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

local TEXTS = {}

TEXTS.ruRU = {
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
	["Otherwise the helpful spell on yourself"] = "Иначе помогающее — на себя",
	["Pick a spell from your spellbook. Or just type in the box: the list shows the matching spells."] =
		"Выбрать заклинание из книги. Можно и просто печатать в поле: список покажет подходящие заклинания.",
	["Pick up the macro"] = "Взять макрос",
	["Rank to cast"] = "Какой ранг колдовать",
	["Settings look"] = "Стиль настроек",
	["Skip dead units (turn off for resurrection)"] = "Пропускать мёртвых (выключите для воскрешения)",
	["Stored in"] = "Где хранить",
	["Taken: %s."] = "Занято: %s.",
	["The addon was updated while the game was running. Restart the game to finish: /reload does not load new files."] =
		"Аддон обновился, пока игра была запущена. Перезапустите игру: /reload не загружает новые файлы.",
	["The game runs that instead of the macro."] = "Игра выполняет это вместо макроса.",
	["The highest one follows you as you learn new ranks; a rank chosen here stays."] =
		"Высший меняется сам, когда вы учите новые ранги; выбранный здесь ранг остаётся.",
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
	["Area spell, at the cursor"] = "По области, под курсор",
	["Nobody suitable under the mouse: the focus first"] = "Под мышкой никого подходящего — сначала фокус",
	["The spell lands on the ground under the mouse at once, without the targeting circle (Blizzard, Rain of Fire). The other spell still goes to the unit under the mouse. The focus, the target and yourself are left out."] = "Заклинание сразу ложится на землю под мышкой, без круга прицеливания (Снежная буря, Огненный ливень). Другое заклинание по-прежнему уходит тому, кто под мышкой. Фокус, цель и вы сами не учитываются.",
	["no"] = "нет",
	["the harmful spell"] = "атакующее",
	["the helpful spell"] = "помогающее",
}

TEXTS.deDE = {
	HELP = "Wähle einen hilfreichen Zauber für Freunde und einen schädlichen für Feinde, oder nur einen davon: das Addon schreibt ein normales Makro. "
		.. "Zieh sein Symbol auf eine Aktionsleiste. Ziel ist die Einheit unter der Maus, auch auf Einheitenfenstern.",
	["%s (\"%s\")"] = "%s („%s“)",
	["%s: %s runs \"%s\" instead of the macro, so the spell for that key is not cast. The addon's settings (/dmo) can free it."] =
		"%s: %s führt „%s“ statt des Makros aus, daher wird der Zauber für diese Taste nicht gewirkt. In den Einstellungen des Addons (/dmo) kannst du sie freigeben.",
	["(not installed)"] = "(nicht installiert)",
	["Alt is also the game's self-cast key by default: with it held, a cast without a unit may go to you."] =
		"Alt ist im Spiel standardmäßig auch die Selbstwirktaste: bei gedrückter Taste kann ein Zauber ohne Einheit auf dich gehen.",
	["Cast instead of the one above: another spell or another rank. %s with the key of the macro must not be bound to anything else: the addon tells you when it is."] =
		"Wird statt des Zaubers darüber gewirkt: ein anderer Zauber oder ein anderer Rang. %s mit der Taste des Makros darf nicht anders belegt sein: ist es belegt, sagt dir das Addon Bescheid.",
	["Changes made in combat are written after combat."] = "Änderungen im Kampf werden nach dem Kampf geschrieben.",
	["Click: settings"] = "Klick: Einstellungen",
	["Commands:"] = "Befehle:",
	["Delete %s from the list?"] = "%s aus der Liste löschen?",
	["Delete the macro %s? It disappears from your macros and action bars."] = "Makro %s löschen? Es verschwindet aus deinen Makros und Aktionsleisten.",
	["Delete"] = "Löschen",
	["Drag a spell from the spellbook here. Right click: clear."] = "Zieh einen Zauber aus dem Zauberbuch hierher. Rechtsklick: leeren.",
	["Drag this icon to an action bar. The macro is also in the game's macro window (/macro)."] =
		"Zieh dieses Symbol auf eine Aktionsleiste. Das Makro steht auch im Makrofenster des Spiels (/macro).",
	["Edit the macro by hand"] = "Makro von Hand bearbeiten",
	["EllesmereUI is not installed."] = "EllesmereUI ist nicht installiert.",
	["Enemy"] = "Feind",
	["Shared window"] = "Gemeinsames Fenster",
	["Free the keys"] = "Tasten lösen",
	["Freed: %s."] = "Freigegeben: %s.",
	["Friend"] = "Freund",
	["Harmful spell: enemy under the mouse"] = "Schädlicher Zauber: Feind unter der Maus",
	["Helpful spell while %s is held"] = "Hilfreicher Zauber, während %s gedrückt ist",
	["Helpful spell: friend under the mouse"] = "Hilfreicher Zauber: Freund unter der Maus",
	["Key bindings cannot be changed in combat."] = "Im Kampf kann die Tastaturbelegung nicht geändert werden.",
	["Macro name"] = "Makroname",
	["Macros"] = "Makros",
	["Macros cannot be changed in combat."] = "Im Kampf können Makros nicht geändert werden.",
	["Macros that cast on the unit under the mouse, written for you."] = "Makros, die auf die Einheit unter der Maus wirken, für dich geschrieben.",
	["Mouseover macros"] = "Mouseover-Makros",
	["New macro"] = "Neues Makro",
	["No free macro slot there."] = "Dort ist kein Makroplatz frei.",
	["No macros yet. Open the settings with /dmo."] = "Noch keine Makros. Öffne die Einstellungen mit /dmo.",
	["No macros yet: press \"New macro\"."] = "Noch keine Makros: klick auf „Neues Makro“.",
	["Nobody suitable under the mouse: cast on the target"] = "Niemand Passendes unter der Maus: aufs Ziel",
	["Otherwise the helpful spell on yourself"] = "Sonst der hilfreiche Zauber auf dich",
	["Pick a spell from your spellbook. Or just type in the box: the list shows the matching spells."] =
		"Wähle einen Zauber aus deinem Zauberbuch. Oder tippe einfach in das Feld: die Liste zeigt die passenden Zauber.",
	["Pick up the macro"] = "Makro aufnehmen",
	["Rank to cast"] = "Zu wirkender Rang",
	["Settings look"] = "Aussehen",
	["Skip dead units (turn off for resurrection)"] = "Tote überspringen (aus für Wiederbelebung)",
	["Stored in"] = "Gespeichert in",
	["Taken: %s."] = "Belegt: %s.",
	["The addon was updated while the game was running. Restart the game to finish: /reload does not load new files."] =
		"Das Addon wurde bei laufendem Spiel aktualisiert. Starte das Spiel neu, um abzuschließen: /reload lädt keine neuen Dateien.",
	["The game runs that instead of the macro."] = "Das Spiel führt das statt des Makros aus.",
	["The highest one follows you as you learn new ranks; a rank chosen here stays."] =
		"Der höchste Rang steigt mit, wenn du neue Ränge lernst; ein hier gewählter Rang bleibt.",
	["There is already a macro named %s."] = "Es gibt bereits ein Makro namens %s.",
	["Too long: a game macro holds 255 bytes. Take out a spell or a fallback, or shorten the macro by hand."] =
		"Zu lang: ein Makro fasst 255 Byte. Entferne einen Zauber oder eine Ausweichoption, oder kürze das Makro von Hand.",
	["Unbind %s? With the key of the macro they will then reach the macro. You can bind them again in the game's key bindings."] =
		"Belegung von %s entfernen? Zusammen mit der Taste des Makros erreichen sie dann das Makro. Du kannst sie in der Tastaturbelegung des Spiels wieder belegen.",
	["Unknown spell: %s"] = "Unbekannter Zauber: %s",
	["character macros"] = "Charaktermakros",
	["choose the look of the settings"] = "Aussehen der Einstellungen wählen",
	["deleted from your macros"] = "aus deinen Makros gelöscht",
	["error, please report it:"] = "Fehler, bitte melde ihn:",
	["general macros"] = "allgemeine Makros",
	["highest"] = "höchster",
	["in your macros: drag it to a bar"] = "fertig: auf eine Leiste ziehen",
	["macro is too long"] = "Makro ist zu lang",
	["no free macro slot"] = "kein Makroplatz frei",
	["no spells"] = "keine Zauber",
	["not created yet"] = "noch nicht erstellt",
	["not in your spellbook"] = "nicht in deinem Zauberbuch",
	["open settings"] = "Einstellungen öffnen",
	["own macro"] = "eigenes Makro",
	["show the macros in chat"] = "Makros im Chat anzeigen",
	["Area spell, at the cursor"] = "Flächenzauber, am Mauszeiger",
	["Nobody suitable under the mouse: the focus first"] = "Niemand Passendes unter der Maus: erst Fokus",
	["The spell lands on the ground under the mouse at once, without the targeting circle (Blizzard, Rain of Fire). The other spell still goes to the unit under the mouse. The focus, the target and yourself are left out."] = "Der Zauber trifft sofort den Boden unter der Maus, ohne Zielkreis (Blizzard, Feuerregen). Der andere Zauber geht weiterhin auf die Einheit unter der Maus. Fokus, Ziel und du selbst bleiben außen vor.",
	["no"] = "nein",
	["the harmful spell"] = "schädlicher Zauber",
	["the helpful spell"] = "hilfreicher Zauber",
}

TEXTS.frFR = {
	HELP = "Choisissez un sort bénéfique pour les alliés et un sort nuisible pour les ennemis, ou un seul des deux : l'addon écrit une macro ordinaire. "
		.. "Faites glisser son icône sur une barre d'action. La cible est l'unité sous la souris, cadres d'unité compris.",
	["%s (\"%s\")"] = "%s (« %s »)",
	["%s: %s runs \"%s\" instead of the macro, so the spell for that key is not cast. The addon's settings (/dmo) can free it."] =
		"%s : %s lance « %s » au lieu de la macro, le sort de cette touche n'est donc pas lancé. Les options de l'addon (/dmo) permettent de la libérer.",
	["(not installed)"] = "(non installé)",
	["Alt is also the game's self-cast key by default: with it held, a cast without a unit may go to you."] =
		"Alt est aussi par défaut la touche de lancement sur soi : maintenue, un sort sans unité peut vous être destiné.",
	["Cast instead of the one above: another spell or another rank. %s with the key of the macro must not be bound to anything else: the addon tells you when it is."] =
		"Lancé à la place de celui du dessus : un autre sort ou un autre rang. %s avec la touche de la macro ne doit être associé à rien d'autre : l'addon vous prévient si c'est le cas.",
	["Changes made in combat are written after combat."] = "Les changements faits en combat sont écrits après le combat.",
	["Click: settings"] = "Clic : options",
	["Commands:"] = "Commandes :",
	["Delete %s from the list?"] = "Supprimer %s de la liste ?",
	["Delete the macro %s? It disappears from your macros and action bars."] = "Supprimer la macro %s ? Elle disparaît de vos macros et de vos barres d'action.",
	["Delete"] = "Supprimer",
	["Drag a spell from the spellbook here. Right click: clear."] = "Glissez ici un sort du grimoire. Clic droit : vider.",
	["Drag this icon to an action bar. The macro is also in the game's macro window (/macro)."] =
		"Faites glisser cette icône sur une barre d'action. La macro figure aussi dans la fenêtre des macros du jeu (/macro).",
	["Edit the macro by hand"] = "Modifier la macro à la main",
	["EllesmereUI is not installed."] = "EllesmereUI n'est pas installé.",
	["Enemy"] = "Ennemi",
	["Shared window"] = "Fenêtre commune",
	["Free the keys"] = "Libérer",
	["Freed: %s."] = "Libéré : %s.",
	["Friend"] = "Allié",
	["Harmful spell: enemy under the mouse"] = "Sort nuisible : ennemi sous la souris",
	["Helpful spell while %s is held"] = "Sort bénéfique tant que %s est maintenu",
	["Helpful spell: friend under the mouse"] = "Sort bénéfique : allié sous la souris",
	["Key bindings cannot be changed in combat."] = "Impossible de modifier les raccourcis en combat.",
	["Macro name"] = "Nom de la macro",
	["Macros"] = "Macros",
	["Macros cannot be changed in combat."] = "Impossible de modifier les macros en combat.",
	["Macros that cast on the unit under the mouse, written for you."] = "Des macros qui lancent sur l'unité sous la souris, écrites pour vous.",
	["Mouseover macros"] = "Macros au survol",
	["New macro"] = "Nouvelle macro",
	["No free macro slot there."] = "Aucun emplacement de macro libre ici.",
	["No macros yet. Open the settings with /dmo."] = "Aucune macro pour l'instant. Ouvrez les options avec /dmo.",
	["No macros yet: press \"New macro\"."] = "Aucune macro : cliquez sur « Nouvelle macro ».",
	["Nobody suitable under the mouse: cast on the target"] = "Personne de valable sous la souris : la cible",
	["Otherwise the helpful spell on yourself"] = "Sinon le sort bénéfique sur vous",
	["Pick a spell from your spellbook. Or just type in the box: the list shows the matching spells."] =
		"Choisissez un sort de votre grimoire. Ou tapez simplement dans le champ : la liste affiche les sorts correspondants.",
	["Pick up the macro"] = "Prendre la macro",
	["Rank to cast"] = "Rang à lancer",
	["Settings look"] = "Apparence",
	["Skip dead units (turn off for resurrection)"] = "Ignorer les morts (décocher pour ressusciter)",
	["Stored in"] = "Enregistrée dans",
	["Taken: %s."] = "Déjà pris : %s.",
	["The addon was updated while the game was running. Restart the game to finish: /reload does not load new files."] =
		"L'addon a été mis à jour pendant que le jeu tournait. Redémarrez le jeu pour terminer : /reload ne charge pas les nouveaux fichiers.",
	["The game runs that instead of the macro."] = "Le jeu exécute cela au lieu de la macro.",
	["The highest one follows you as you learn new ranks; a rank chosen here stays."] =
		"Le rang le plus élevé suit l'apprentissage de nouveaux rangs ; un rang choisi ici reste.",
	["There is already a macro named %s."] = "Il existe déjà une macro nommée %s.",
	["Too long: a game macro holds 255 bytes. Take out a spell or a fallback, or shorten the macro by hand."] =
		"Trop long : une macro contient 255 octets. Retirez un sort ou une solution de repli, ou raccourcissez la macro à la main.",
	["Unbind %s? With the key of the macro they will then reach the macro. You can bind them again in the game's key bindings."] =
		"Retirer le raccourci %s ? Avec la touche de la macro, ces combinaisons atteindront alors la macro. Vous pourrez les réassigner dans les raccourcis du jeu.",
	["Unknown spell: %s"] = "Sort inconnu : %s",
	["character macros"] = "macros du personnage",
	["choose the look of the settings"] = "choisir l'apparence des options",
	["deleted from your macros"] = "supprimée de vos macros",
	["error, please report it:"] = "erreur, merci de la signaler :",
	["general macros"] = "macros générales",
	["highest"] = "maximal",
	["in your macros: drag it to a bar"] = "prête : glissez-la sur une barre",
	["macro is too long"] = "macro trop longue",
	["no free macro slot"] = "aucun emplacement libre",
	["no spells"] = "aucun sort",
	["not created yet"] = "pas encore créée",
	["not in your spellbook"] = "absent de votre grimoire",
	["open settings"] = "ouvrir les options",
	["own macro"] = "macro perso",
	["show the macros in chat"] = "afficher les macros dans la discussion",
	["Area spell, at the cursor"] = "Sort de zone, au curseur",
	["Nobody suitable under the mouse: the focus first"] = "Personne sous la souris : d'abord focalisation",
	["The spell lands on the ground under the mouse at once, without the targeting circle (Blizzard, Rain of Fire). The other spell still goes to the unit under the mouse. The focus, the target and yourself are left out."] = "Le sort tombe aussitôt au sol sous la souris, sans le cercle de ciblage (Blizzard, Pluie de feu). L'autre sort va toujours à l'unité sous la souris. La focalisation, la cible et vous-même êtes ignorés.",
	["no"] = "non",
	["the harmful spell"] = "le sort nuisible",
	["the helpful spell"] = "le sort bénéfique",
}

for key, value in pairs(TEXTS[GetLocale()] or {}) do
	L[key] = value
end
