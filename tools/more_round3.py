"""Runde 3 (2026-12-04): flere spillere, målvakter og stadioner mot repetisjon.

Kjør:  python tools/more_round3.py
Samme regler som more_players.py / more_stadiums.py (bare fri lisens). Bare menn.
Etterpå: python tools/face_crops.py, python tools/bundle_media.py, gå gjennom bildene,
python tools/make_geo.py og python tools/make_media_answers.py.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import more_players as mp  # noqa: E402
import more_stadiums as ms  # noqa: E402

GK = """Gianluigi Donnarumma=Italia; Ørjan Nyland=Norge; Aaron Ramsdale=England; Robert Sánchez (footballer)|Robert Sánchez=Spania;
Giorgi Mamardashvili=Georgia; Wojciech Szczęsny=Polen; Mile Svilar=Serbia; Anatoliy Trubin=Ukraina; Lucas Chevalier=Frankrike;
Brice Samba=Frankrike; Mark Flekken=Nederland; Dean Henderson=England; James Trafford=England; Egil Selvik=Norge;
Péter Gulácsi=Ungarn; Matz Sels=Belgia; Koen Casteels=Belgia; Simon Mignolet=Belgia; Marco Carnesecchi=Italia;
Ivan Provedel=Italia; Salvatore Sirigu=Italia; Hugo Souza=Brasil; Weverton (footballer, born 1987)|Weverton=Brasil;
Gerónimo Rulli=Argentina; Franco Armani=Argentina; Sergio Romero=Argentina; Fernando Muslera=Uruguay;
David Ospina=Colombia; Maarten Stekelenburg=Nederland; Jasper Cillessen=Nederland; Tim Krul=Nederland;
Igor Akinfeev=Russland; Robert Green (footballer, born 1980)|Robert Green=England"""

OUT = """Gavi (footballer)|Gavi=Spania; Pau Cubarsí=Spania; Fabián Ruiz=Spania; Mikel Merino=Spania; Ferran Torres=Spania;
Marco Asensio=Spania; Isco=Spania; Cesc Fàbregas=Spania; Santi Cazorla=Spania; Juan Mata=Spania;
Bradley Barcola=Frankrike; Marcus Thuram=Frankrike; Eduardo Camavinga=Frankrike; Jules Koundé=Frankrike;
Dayot Upamecano=Frankrike; Theo Hernandez=Frankrike; Raphaël Varane=Frankrike; Blaise Matuidi=Frankrike;
Samir Nasri=Frankrike; Lilian Thuram=Frankrike; Marcel Desailly=Frankrike; Robert Pires=Frankrike;
Ollie Watkins=England; Anthony Gordon (footballer)|Anthony Gordon=England; Kobbie Mainoo=England; Eberechi Eze=England;
Marc Guéhi=England; Steven Gerrard=England; Ashley Cole=England; Peter Crouch=England; Jamie Carragher=England;
Nico Schlotterbeck=Tyskland; Jonathan Tah=Tyskland; Niclas Füllkrug=Tyskland; Mario Götze=Tyskland; Marco Reus=Tyskland;
Per Mertesacker=Tyskland; Lukas Podolski=Tyskland; Mats Hummels=Tyskland; Jérôme Boateng=Tyskland;
Sandro Tonali=Italia; Alessandro Bastoni=Italia; Gianluca Scamacca=Italia; Mario Balotelli=Italia; Leonardo Bonucci=Italia;
Marco Verratti=Italia; Ciro Immobile=Italia; Christian Vieri=Italia; Gonçalo Ramos=Portugal; Pedro Neto=Portugal;
João Neves=Portugal; Nuno Mendes (footballer, born 2002)|Nuno Mendes=Portugal; Pepe (footballer, born 1983)|Pepe=Portugal;
Ricardo Quaresma=Portugal; Nani=Portugal; Endrick (footballer, born 2006)|Endrick=Brasil; Savinho=Brasil;
Bruno Guimarães=Brasil; Marquinhos=Brasil; Richarlison=Brasil; Gabriel Jesus=Brasil; Roberto Firmino=Brasil;
Lúcio=Brasil; Adriano (footballer, born February 1982)|Adriano=Brasil; Cristian Romero=Argentina; Rodrigo De Paul=Argentina;
Nicolás Otamendi=Argentina; Alejandro Garnacho=Argentina; Gonzalo Higuaín=Argentina; Hernán Crespo=Argentina;
Ryan Gravenberch=Nederland; Xavi Simons=Nederland; Nathan Aké=Nederland; Denzel Dumfries=Nederland;
Patrick Kluivert=Nederland; Youri Tielemans=Belgia; Axel Witsel=Belgia; Vincent Kompany=Belgia; Leandro Trossard=Belgia;
Julian Ryerson=Norge; Kristoffer Ajer=Norge; Patrick Berg=Norge; Andreas Schjelderup=Norge; Morten Thorsby=Norge;
Anthony Elanga=Sverige; Victor Lindelöf=Sverige; Simon Kjær=Danmark; Morten Hjulmand=Danmark; Mikkel Damsgaard=Danmark;
Dominik Szoboszlai=Ungarn; Piotr Zieliński=Polen; Marcel Sabitzer=Østerrike; Marko Arnautović=Østerrike;
Scott McTominay=Skottland; John McGinn=Skottland; Aaron Ramsey=Wales; Evan Ferguson=Irland; Kenan Yıldız=Tyrkia;
Benjamin Šeško=Slovenia; Mykhailo Mudryk=Ukraina; Omar Marmoush=Egypt; Nicolas Jackson=Senegal;
Serhou Guirassy=Guinea; Ademola Lookman=Nigeria; Thomas Partey=Ghana; Hirving Lozano=Mexico; Raúl Jiménez=Mexico;
Weston McKennie=USA; Jonathan David=Canada; Wataru Endo=Japan; Hwang Hee-chan=Sør-Korea; Luis Suárez=Uruguay;
Federico Valverde=Uruguay; Manuel Ugarte (footballer)|Manuel Ugarte=Uruguay"""

# (wikipedia-tittel, visningsnavn, klubb, land, by)
STADIUMS = [
    ("Goodison Park", None, None, None, None),  # fjernet tidligere, hentes ikke
    ("Vicarage Road", "Vicarage Road", "Watford", "England", "Watford"),
    ("Kenilworth Road", "Kenilworth Road", "Luton Town", "England", "Luton"),
    ("Bet365 Stadium", "Bet365 Stadium", "Stoke City", "England", "Stoke-on-Trent"),
    ("The Hawthorns", "The Hawthorns", "West Bromwich Albion", "England", "West Bromwich"),
    ("Pride Park Stadium", "Pride Park", "Derby County", "England", "Derby"),
    ("Fratton Park", "Fratton Park", "Portsmouth", "England", "Portsmouth"),
    ("Brentford Community Stadium", "Gtech Community Stadium", "Brentford", "England", "London"),
    ("Cardiff City Stadium", "Cardiff City Stadium", "Cardiff City", "Wales", "Cardiff"),
    ("Swansea.com Stadium", "Swansea.com Stadium", "Swansea City", "Wales", "Swansea"),
    ("Easter Road", "Easter Road", "Hibernian", "Skottland", "Edinburgh"),
    ("Aviva Stadium", "Aviva Stadium", "Landslaget (Irland)", "Irland", "Dublin"),
    ("Windsor Park", "Windsor Park", "Linfield", "Nord-Irland", "Belfast"),
    ("Coliseum (Getafe)", "Coliseum", "Getafe", "Spania", "Getafe"),
    ("El Sadar Stadium", "El Sadar", "Osasuna", "Spania", "Pamplona"),
    ("Mendizorrotza Stadium", "Mendizorrotza", "Alavés", "Spania", "Vitoria-Gasteiz"),
    ("José Zorrilla Stadium", "José Zorrilla", "Real Valladolid", "Spania", "Valladolid"),
    ("RCDE Stadium", "RCDE Stadium", "Espanyol", "Spania", "Barcelona"),
    ("La Romareda", "La Romareda", "Real Zaragoza", "Spania", "Zaragoza"),
    ("BayArena", "BayArena", "Bayer Leverkusen", "Tyskland", "Leverkusen"),
    ("Red Bull Arena (Leipzig)", "Red Bull Arena Leipzig", "RB Leipzig", "Tyskland", "Leipzig"),
    ("Deutsche Bank Park", "Deutsche Bank Park", "Eintracht Frankfurt", "Tyskland", "Frankfurt"),
    ("Europa-Park Stadion", "Europa-Park Stadion", "SC Freiburg", "Tyskland", "Freiburg"),
    ("Mewa Arena", "Mewa Arena", "Mainz 05", "Tyskland", "Mainz"),
    ("Max-Morlock-Stadion", "Max-Morlock-Stadion", "1. FC Nürnberg", "Tyskland", "Nürnberg"),
    ("Fritz-Walter-Stadion", "Fritz-Walter-Stadion", "Kaiserslautern", "Tyskland", "Kaiserslautern"),
    ("Stadio Friuli", "Stadio Friuli", "Udinese", "Italia", "Udine"),
    ("Stadio Atleti Azzurri d'Italia", "Gewiss Stadium", "Atalanta", "Italia", "Bergamo"),
    ("Stadio Renzo Barbera", "Stadio Renzo Barbera", "Palermo", "Italia", "Palermo"),
    ("Stadio San Nicola", "Stadio San Nicola", "Bari", "Italia", "Bari"),
    ("Stade Bollaert-Delelis", "Stade Bollaert-Delelis", "Lens", "Frankrike", "Lens"),
    ("Roazhon Park", "Roazhon Park", "Rennes", "Frankrike", "Rennes"),
    ("Stade de la Meinau", "Stade de la Meinau", "Strasbourg", "Frankrike", "Strasbourg"),
    ("Stadium de Toulouse", "Stadium de Toulouse", "Toulouse", "Frankrike", "Toulouse"),
    ("Matmut Atlantique", "Matmut Atlantique", "Bordeaux", "Frankrike", "Bordeaux"),
    ("De Grolsch Veste", "De Grolsch Veste", "FC Twente", "Nederland", "Enschede"),
    ("Estádio do Bessa", "Estádio do Bessa", "Boavista", "Portugal", "Porto"),
    ("Red Bull Arena (Salzburg)", "Red Bull Arena Salzburg", "RB Salzburg", "Østerrike", "Salzburg"),
    ("Stadion Wankdorf", "Stadion Wankdorf", "Young Boys", "Sveits", "Bern"),
    ("Toumba Stadium", "Toumba", "PAOK", "Hellas", "Thessaloniki"),
    ("Karaiskakis Stadium", "Karaiskakis", "Olympiakos", "Hellas", "Pireus"),
    ("Stadion Poljud", "Poljud", "Hajduk Split", "Kroatia", "Split"),
    ("Donbass Arena", "Donbass Arena", "Sjakhtar Donetsk", "Ukraina", "Donetsk"),
    ("Friends Arena", None, None, None, None),  # finnes som Strawberry Arena
    ("Ullevi", "Ullevi", "IFK Göteborg", "Sverige", "Göteborg"),
    ("Eleda Stadion", "Eleda Stadion", "Malmö FF", "Sverige", "Malmö"),
    ("Skagerak Arena", "Skagerak Arena", "Odd", "Norge", "Skien"),
    ("Color Line Stadion", "Color Line Stadion", "Aalesund", "Norge", "Ålesund"),
    ("Estádio Beira-Rio", "Beira-Rio", "Internacional", "Brasil", "Porto Alegre"),
    ("Arena do Grêmio", "Arena do Grêmio", "Grêmio", "Brasil", "Porto Alegre"),
    ("Estadio Libertadores de América", "Libertadores de América", "Independiente", "Argentina", "Avellaneda"),
    ("Estadio Presidente Perón", "El Cilindro", "Racing Club", "Argentina", "Avellaneda"),
    ("Estadio Akron", "Estadio Akron", "Guadalajara", "Mexico", "Guadalajara"),
    ("Mercedes-Benz Stadium", "Mercedes-Benz Stadium", "Atlanta United", "USA", "Atlanta"),
    ("BC Place", "BC Place", "Vancouver Whitecaps", "Canada", "Vancouver"),
]


def players(block, pos):
    out = []
    for entry in block.replace("\n", " ").split(";"):
        left, nat = entry.strip().split("=")
        wiki, _, name = left.partition("|")
        out.append((wiki, name or wiki, nat, pos))
    return out


def stadium_list():
    return [s for s in STADIUMS if s[1]]


if __name__ == "__main__":
    ms.EXTRA = [s[:4] for s in stadium_list()]
    ms.main()
    mp.NEW = players(GK, "GK") + players(OUT, "UT")
    mp.main()
