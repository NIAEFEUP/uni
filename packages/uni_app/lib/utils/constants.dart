enum Campus {
  baixa(1, 'Baixa da Cidade'),
  asprela(2, 'Asprela'),
  campoAlegre(3, 'Campo Alegre');

  const Campus(this.id, this.label);
  final int id;
  final String label;
}

enum Faculty {
  fbaup(Campus.baixa),
  fdup(Campus.baixa),
  ffup(Campus.baixa),
  icbas(Campus.baixa),
  esep(Campus.asprela),
  fadeup(Campus.asprela),
  fep(Campus.asprela),
  feup(Campus.asprela),
  fmdup(Campus.asprela),
  fmup(Campus.asprela),
  fpceup(Campus.asprela),
  faup(Campus.campoAlegre),
  fcnaup(Campus.campoAlegre),
  fcup(Campus.campoAlegre),
  flup(Campus.campoAlegre);

  const Faculty(this.campus);
  final Campus campus;
}

const realm = 'https://open-id.up.pt/realms/sigarra';
const clientId = 'mobile-app-uni';
