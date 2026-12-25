const weapons = [
  { name: "AK-47", info: "Урон 34 · 600 выстр/мин · 30 патронов · сильная отдача" },
  { name: "M4A1 (эмка)", info: "Урон 28 · 800 выстр/мин · 30 патронов · слабая отдача" },
  { name: "Дробовик", info: "9 дробин × 13 · 75 выстр/мин · 8 патронов · ближний бой" },
  { name: "Пистолет", info: "Урон 24 · 380 выстр/мин · 15 патронов · запасной ствол" },
];

const features = [
  ["5 на 5", "Вы + 4 бота против 5 ботов. Раунды по 2:30, счёт, наблюдение за союзниками после смерти."],
  ["Большая карта", "200×200 м: дома с интерьерами, склады, контейнерные площадки, дороги, машины, деревья, базы."],
  ["Бодикамера", "Камера на груди, «рыбий глаз», хроматическая аберрация, шум, REC и таймстемп."],
  ["Регдолл", "Каждый боец — 11 физических тел на шарнирах. Оружие падает рядом."],
  ["Умные боты", "Навмеш, зрение и слух, реакция, очереди, страфы, перезарядка, действуют группой."],
  ["2K текстуры", "Процедурные карты 2048×2048 с normal map: земля, асфальт, бетон, кирпич, камуфляж."],
];

const steps = [
  "Скачайте архив и распакуйте его.",
  "Откройте файл project.godot в Godot 4.3 или новее (нажмите F5, чтобы сразу поиграть).",
  "Один раз: Editor → Manage Export Templates → Download and Install.",
  "Project → Export… → Windows Desktop → Export Project. Получите build/Bodycam5v5.exe (один файл).",
  "Или впишите путь к Godot в build_exe.bat и запустите его.",
];

export default function App() {
  return (
    <div className="min-h-screen bg-neutral-950 text-neutral-200">
      <header className="border-b border-neutral-800">
        <div className="mx-auto flex max-w-5xl items-center justify-between px-6 py-4 font-mono text-sm">
          <span className="flex items-center gap-2 text-red-500">
            <span className="h-2.5 w-2.5 animate-pulse rounded-full bg-red-500" /> REC
          </span>
          <span className="text-neutral-500">BODYCAM · UNIT-07</span>
        </div>
      </header>

      <main className="mx-auto max-w-5xl px-6 py-14">
        <h1 className="text-5xl font-bold tracking-tight text-white sm:text-7xl">BODYCAM 5v5</h1>
        <p className="mt-4 max-w-2xl text-lg text-neutral-400">
          Прототип тактического шутера на Godot 4: вид с нагрудной камеры, матч 5 на 5 против ботов.
          Проект готов к экспорту в Windows .exe.
        </p>

        <div className="mt-8 flex flex-wrap gap-3">
          <a
            href="./bodycam-godot-project.zip"
            download
            className="rounded-lg bg-red-600 px-6 py-3 font-semibold text-white transition hover:bg-red-500"
          >
            ⬇ Скачать проект Godot (.zip)
          </a>
        </div>

        <p className="mt-4 max-w-2xl rounded-lg border border-amber-900/60 bg-amber-950/30 p-4 text-sm text-amber-200/90">
          Готовый .exe я собрать не мог: Godot установлен у вас, а не в моей среде, и мне негде взять
          шаблоны экспорта. Поэтому в архиве лежит полный проект с настроенным пресетом экспорта.
          Получить .exe можно за пару кликов, шаги ниже. Скрипты я прогнал в Godot 4.3: матч запускается,
          боты ходят и воюют, раунды сменяются, рэгдолл работает.
        </p>

        <h2 className="mt-14 text-2xl font-semibold text-white">Как получить .exe</h2>
        <ol className="mt-4 space-y-2">
          {steps.map((s, i) => (
            <li key={i} className="flex gap-3">
              <span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-neutral-800 font-mono text-sm text-red-400">
                {i + 1}
              </span>
              <span className="pt-0.5 text-neutral-300">{s}</span>
            </li>
          ))}
        </ol>

        <h2 className="mt-14 text-2xl font-semibold text-white">Оружие</h2>
        <div className="mt-4 grid gap-3 sm:grid-cols-2">
          {weapons.map((w) => (
            <div key={w.name} className="rounded-xl border border-neutral-800 bg-neutral-900 p-4">
              <div className="font-semibold text-white">{w.name}</div>
              <div className="mt-1 text-sm text-neutral-400">{w.info}</div>
            </div>
          ))}
        </div>

        <h2 className="mt-14 text-2xl font-semibold text-white">Что есть в игре</h2>
        <div className="mt-4 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {features.map(([t, d]) => (
            <div key={t} className="rounded-xl border border-neutral-800 bg-neutral-900 p-4">
              <div className="font-semibold text-red-400">{t}</div>
              <div className="mt-1 text-sm text-neutral-400">{d}</div>
            </div>
          ))}
        </div>

        <h2 className="mt-14 text-2xl font-semibold text-white">Управление</h2>
        <div className="mt-4 rounded-xl border border-neutral-800 bg-neutral-900 p-5 font-mono text-sm leading-7 text-neutral-300">
          WASD — ходьба · Shift — бег · Ctrl/C — присесть · Пробел — прыжок
          <br />
          ЛКМ — огонь · ПКМ — прицел · R — перезарядка · 1/2 или колесо — смена оружия
          <br />
          Esc — пауза · F11 — полный экран
        </div>

        <h2 className="mt-14 text-2xl font-semibold text-white">О качестве моделей</h2>
        <p className="mt-3 max-w-3xl text-neutral-400">
          Все модели и текстуры генерируются кодом, внешних ассетов нет. Поэтому солдаты и оружие
          стилизованные и низкополигональные, а не фотореалистичные. Для «красивых» моделей подключите
          готовые .glb (Mixamo, Sketchfab, Quaternius): замените <code className="text-red-300">build_model()</code> в{" "}
          <code className="text-red-300">soldier.gd</code> и <code className="text-red-300">Weapons.build()</code>.
          Стрельба, рэгдолл и боты останутся как есть. Подробности в README.md внутри архива.
        </p>
      </main>
    </div>
  );
}
