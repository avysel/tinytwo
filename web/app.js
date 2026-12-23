(function () {
  var cells = [
    ["¹", "1"], ["²", "2"], ["³", "3"], ["⁴", "4"], ["⁵", "5"],
    ["⁶", "6"], ["⁷", "7"], ["⁸", "8"], ["⁹", "9"], ["⁰", "0"],
    ["₂", "A"], ["↑", "Z"], ["≈", "E"], ["≠", "R"], ["≤", "T"],
    ["≥", "Y"], ["×", "U"], ["÷", "I"], ["±", "O"], ["⁻", "P"],
    ["←", "Q"], ["↓", "S"], ["→", "D"], ["¼", "F"], ["½", "G"],
    ["¾", "H"], ["‰", "J"], ["", "K"], ["", "L"], ["", "M"],
    ["√", "W"], ["∞", "X"], ["Δ", "C"], ["π", "V"], ["µ", "B"],
    ["Ø", "N"], ["✓", ","], ["✗", ";"], ["•", ":"], ["", "="]
  ];

  var start = "The area is 12 m";
  var text = start;
  var selected = 1;
  var grid = document.getElementById("grid");
  var doc = document.getElementById("doc");
  var clearButton = document.getElementById("clear");
  var tryButton = document.getElementById("try-two");

  function renderDoc() {
    doc.textContent = "";
    doc.appendChild(document.createTextNode(text));
    var caret = document.createElement("span");
    caret.className = "caret";
    caret.setAttribute("aria-hidden", "true");
    doc.appendChild(caret);
  }

  function markSelected() {
    Array.prototype.forEach.call(grid.children, function (button, index) {
      if (!button.classList.contains("empty")) {
        button.setAttribute("aria-pressed", index === selected ? "true" : "false");
      }
    });
  }

  function insert(symbol, index) {
    if (!symbol) return;
    if (text.length > 80) text = start;
    text += symbol;
    selected = index;
    renderDoc();
    markSelected();
  }

  cells.forEach(function (cell, index) {
    var button = document.createElement("button");
    button.type = "button";
    button.className = cell[0] ? "cell" : "cell empty";
    if (cell[0]) {
      button.setAttribute("aria-label", cell[0] + ", key " + cell[1]);
      button.setAttribute("aria-pressed", index === selected ? "true" : "false");
      var symbol = document.createElement("span");
      symbol.className = "sym";
      symbol.textContent = cell[0];
      var key = document.createElement("span");
      key.className = "key";
      key.textContent = cell[1];
      button.appendChild(symbol);
      button.appendChild(key);
      button.addEventListener("click", function () {
        insert(cell[0], index);
      });
    } else {
      button.tabIndex = -1;
      button.setAttribute("aria-hidden", "true");
    }
    grid.appendChild(button);
  });

  tryButton.addEventListener("click", function () {
    insert("²", 1);
    document.getElementById("demo").scrollIntoView({ block: "nearest" });
  });

  clearButton.addEventListener("click", function () {
    text = start;
    selected = 1;
    renderDoc();
    markSelected();
  });

  renderDoc();
})();
