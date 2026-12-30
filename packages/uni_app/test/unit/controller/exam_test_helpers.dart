import 'package:http/http.dart' as http;
import 'package:uni/session/flows/credentials/session.dart';

const noExamsPage =
    '<h2>Mapa de Exames</h2><p>Não foi encontrado qualquer registo.</p>';

const loginPage = '<h1>Autenticação</h1>';

String examRow({
  int occurrId = 101,
  String type = 'Normal - Época Normal (1ºS)',
  String name = 'Bases de Dados',
  String date = '2099-01-13',
  String start = '17:00',
  String end = '19:00',
  String rooms = 'B104, B208',
}) =>
    '<tr><td>2098/2099</td><td>$type</td>'
    '<td><a href="ucurr_geral.ficha_uc_view?pv_ocorrencia_id=$occurrId">'
    '$name</a> (P)</td>'
    '<td>terça-feira</td><td>$date</td><td>$start</td><td>$end</td>'
    '<td>$rooms</td></tr>';

String examsPage(List<String> rows) =>
    '<table class="dadossz"><tr><th>Ano Letivo</th></tr>${rows.join()}</table>';

String courseUnitPage(String acronym) =>
    '<h1>Bases de Dados</h1><table class="formulario"><tr>'
    '<td class="formulario-legenda">Código:</td><td>L.EIC012</td>'
    '<td class="formulario-legenda">Sigla:</td><td>$acronym</td>'
    '</tr></table><table><tr><th>Sigla</th></tr></table>';

http.Response htmlResponse(String body) => http.Response(
  body,
  200,
  headers: {'content-type': 'text/html; charset=iso-8859-15'},
);

CredentialsSession testSession(List<String> faculties) => CredentialsSession(
  username: 'up202000000',
  password: 'password',
  cookies: [],
  faculties: faculties,
);
