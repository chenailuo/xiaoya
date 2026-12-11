(() => {
  const qs = (s, el = document) => el.querySelector(s);
  const qsa = (s, el = document) => [...el.querySelectorAll(s)];

  function setDevice(mode) {
    qsa("[data-device-wrap]").forEach((wrap) => {
      wrap.classList.toggle("is-visible", wrap.dataset.deviceWrap === mode);
    });
    qsa("[data-device-chip]").forEach((chip) => {
      chip.classList.toggle("is-active", chip.dataset.deviceChip === mode);
    });
  }

  function setScreen(name) {
    qsa(".app").forEach((app) => {
      qsa(".screen", app).forEach((sc) => {
        sc.classList.toggle("is-active", sc.dataset.screen === name);
      });
    });
    qsa("[data-screen-chip]").forEach((chip) => {
      chip.classList.toggle("is-active", chip.dataset.screenChip === name);
    });
  }

  function setLessonStage(stage) {
    qsa(".app").forEach((app) => {
      qsa(".lesson-stage", app).forEach((st) => {
        st.classList.toggle("is-active", st.dataset.stage === stage);
      });
      qsa(".stage-switcher button", app).forEach((btn) => {
        btn.classList.toggle("is-active", btn.dataset.stageBtn === stage);
      });
      qsa(".stage-dots span", app).forEach((dot) => {
        const order = ["intro", "learn", "speak", "game", "reward"];
        const idx = order.indexOf(stage);
        const di = Number(dot.dataset.i);
        dot.classList.toggle("done", di < idx);
        dot.classList.toggle("now", di === idx);
      });
    });
  }

  qsa("[data-device-chip]").forEach((chip) => {
    chip.addEventListener("click", () => setDevice(chip.dataset.deviceChip));
  });

  qsa("[data-screen-chip]").forEach((chip) => {
    chip.addEventListener("click", () => setScreen(chip.dataset.screenChip));
  });

  qsa("[data-open-screen]").forEach((btn) => {
    btn.addEventListener("click", () => setScreen(btn.dataset.openScreen));
  });

  qsa("[data-stage-btn]").forEach((btn) => {
    btn.addEventListener("click", () => setLessonStage(btn.dataset.stageBtn));
  });

  qsa(".pace-opt").forEach((opt) => {
    opt.addEventListener("click", () => {
      const group = opt.closest(".pace-row");
      qsa(".pace-opt", group).forEach((o) => o.classList.toggle("is-selected", o === opt));
    });
  });

  qsa(".week-day").forEach((day) => {
    day.addEventListener("click", () => day.classList.toggle("is-on"));
  });

  qsa(".toggle").forEach((tog) => {
    tog.addEventListener("click", () => tog.classList.toggle("is-on"));
  });

  qsa(".game-tile").forEach((tile) => {
    tile.addEventListener("click", () => {
      if (tile.dataset.answer === "1") {
        tile.classList.add("is-correct");
        setTimeout(() => setLessonStage("reward"), 450);
      } else {
        tile.animate(
          [{ transform: "translateX(0)" }, { transform: "translateX(-6px)" }, { transform: "translateX(6px)" }, { transform: "translateX(0)" }],
          { duration: 280 }
        );
      }
    });
  });

  // confetti colors for reward stage
  qsa(".confetti").forEach((layer) => {
    const colors = ["#ff8b6a", "#ffc94a", "#3dceb8", "#7ec8d8", "#b8efd4"];
    for (let i = 0; i < 18; i++) {
      const bit = document.createElement("i");
      bit.style.left = `${Math.random() * 100}%`;
      bit.style.background = colors[i % colors.length];
      bit.style.animationDelay = `${Math.random() * 1.8}s`;
      bit.style.animationDuration = `${1.8 + Math.random()}s`;
      layer.appendChild(bit);
    }
  });

  setDevice("ipad");
  setScreen("today");
  setLessonStage("intro");
})();
