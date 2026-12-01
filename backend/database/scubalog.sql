-- ScubaLog database. MySQL runs this file the first time the "database"
-- container starts (with an empty volume). To run it again:
--   docker compose down -v   and then   docker compose up -d --build
--
-- The dives below are the ones that used to be in assets/json
-- (public_dives.json and user_dives.json), plus a few extra public dives
-- so the Explore feed has several pages.

SET NAMES utf8mb4;

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  -- The password is never stored as plain text, only its SHA-256 hash
  password_hash CHAR(64) NOT NULL
);

CREATE TABLE dives (
  id INT AUTO_INCREMENT PRIMARY KEY,
  -- Owner of a logbook dive. NULL for the public dives shown in Explore,
  -- which have the diver's name instead.
  owner_id INT NULL,
  diver_name VARCHAR(100) NULL,
  -- Required fields
  location VARCHAR(120) NOT NULL,
  date DATE NOT NULL,
  max_depth_meters DOUBLE NOT NULL,
  bottom_time_minutes INT NOT NULL,
  -- Optional fields
  notes TEXT NULL,
  water_temp_celsius DOUBLE NULL,
  visibility_meters DOUBLE NULL,
  gas_type VARCHAR(20) NULL,
  tank_size_liters DOUBLE NULL,
  start_pressure_bar INT NULL,
  end_pressure_bar INT NULL,
  buddy VARCHAR(100) NULL,
  equipment VARCHAR(200) NULL,
  weight_kg DOUBLE NULL,
  sea_conditions VARCHAR(20) NULL,
  -- File name of the photo, served by the "files" container
  image VARCHAR(100) NOT NULL DEFAULT 'default_dive.jpg',
  FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE favorites (
  user_id INT NOT NULL,
  dive_id INT NOT NULL,
  PRIMARY KEY (user_id, dive_id), -- a dive is favorited only once per user
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  -- Deleting a dive also removes it from everyone's favorites
  FOREIGN KEY (dive_id) REFERENCES dives(id) ON DELETE CASCADE
);

-- Test accounts (password 123456)
INSERT INTO users (id, name, email, password_hash) VALUES
(1, 'Ana Costa', 'ana@scubalog.com', SHA2('123456', 256)),
(2, 'Bruno Lima', 'bruno@scubalog.com', SHA2('123456', 256));

INSERT INTO dives (id, owner_id, diver_name, location, date, max_depth_meters, bottom_time_minutes, notes, water_temp_celsius, visibility_meters, gas_type, tank_size_liters, start_pressure_bar, end_pressure_bar, buddy, equipment, weight_kg, sea_conditions, image) VALUES
(101, NULL, 'Marina Duarte', 'Fernando de Noronha, PE', '2026-03-14', 28.5, 46, 'Tartarugas por todo lado e um cardume enorme de bicudas perto do naufrágio.', 27, 30, 'Air', 12, 200, 60, 'Pedro Alves', 'Roupa 5 mm, colete tipo jaqueta', 6, 'Calm', 'dive_1.jpg'),
(102, NULL, 'Lucas Ferraz', 'Abrolhos, BA', '2025-11-02', 18.0, 52, 'Chapeirões cheios de vida. Ouvimos baleias jubarte cantando durante a parada de segurança.', 25, 15, 'Air', NULL, NULL, NULL, NULL, NULL, NULL, 'Moderate', 'dive_2.jpg'),
(103, NULL, 'Camila Rocha', 'Bonito, MS', '2026-01-20', 8.0, 35, 'Lagoa de água doce dentro de uma gruta, água cristalina.', 23, 40, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'dive_3.jpg'),
(104, NULL, 'Rafael Nunes', 'Arraial do Cabo, RJ', '2026-06-08', 22.0, 40, NULL, 18, 10, 'Nitrox 32', NULL, NULL, NULL, NULL, NULL, NULL, 'Moderate', 'dive_4.jpg'),
(105, NULL, 'Sofia Martins', 'Mar Vermelho, Egito', '2025-09-27', 32.0, 38, 'Mergulho de correnteza ao longo da parede do recife. Vimos um peixe-napoleão e dois tubarões de recife.', 28, 35, 'Nitrox 32', 12, 210, 70, 'Omar Hassan', NULL, NULL, 'Calm', 'dive_9.jpg'),
(106, NULL, 'Diego Prado', 'Cozumel, México', '2026-02-11', 25.0, 48, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'dive_5.jpg'),
(107, NULL, 'Helena Vieira', 'Raja Ampat, Indonésia', '2026-05-03', 20.5, 58, 'Raias-manta na estação de limpeza. O recife mais colorido que já vi.', 29, 20, 'Air', NULL, NULL, NULL, 'Guia local', 'Roupa curta 3 mm', 4, 'Calm', 'dive_6.jpg'),
(108, NULL, 'Thomas Becker', 'Galápagos, Equador', '2025-12-15', 30.0, 42, 'Correnteza forte, mas valeu a pena: dezenas de tubarões-martelo.', 21, 18, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Rough', 'dive_7.jpg'),
(109, NULL, 'Beatriz Moura', 'Ilha Grande, RJ', '2026-02-08', 14, 48, 'Naufrágio do Pinguino com muitos peixes-frade.', 24, 12, 'Air', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'dive_8.jpg'),
(110, NULL, 'Thiago Prado', 'Porto de Galinhas, PE', '2025-12-27', 9, 40, 'Piscinas naturais na maré baixa, cavalos-marinhos.', 28, 18, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'dive_5.jpg'),
(111, NULL, 'Helena Vasconcelos', 'Great Blue Hole, Belize', '2026-04-02', 40, 22, 'Estalactites a 40 m e tubarões-de-recife na subida.', 26, 35, 'Nitrox 32', 12, 210, 70, NULL, NULL, NULL, 'Calm', 'dive_4.jpg'),
(112, NULL, 'Diego Sampaio', 'Bombinhas, SC', '2025-10-18', 16, 50, 'Reserva do Arvoredo: garoupas grandes e tartarugas.', 19, 10, 'Air', NULL, NULL, NULL, NULL, 'Roupa 7 mm, capuz', 8, 'Moderate', 'dive_3.jpg'),
(113, NULL, 'Juliana Teixeira', 'Grande Barreira de Corais, Austrália', '2026-05-11', 21, 55, 'Corais coloridos e um polvo escondido na rocha.', 25, 25, 'Nitrox 32', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'dive_6.jpg'),
(114, NULL, 'Felipe Araújo', 'Maldivas', '2026-03-03', 25, 45, 'Mergulho de correnteza com raias-manta na estação de limpeza.', 29, 30, 'Nitrox 32', NULL, NULL, NULL, NULL, NULL, NULL, 'Moderate', 'dive_6.jpg'),
(115, NULL, 'Larissa Campos', 'Recife, PE', '2025-09-06', 24, 35, 'Naufrágio Vapor de Baixo, muitos xaréus.', 27, 15, 'Air', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'dive_8.jpg'),
(116, NULL, 'Gustavo Reis', 'Sipadan, Malásia', '2026-06-14', 30, 42, 'Parede vertical, tornado de barracudas.', 29, 30, 'Nitrox 32', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'dive_7.jpg'),
(117, NULL, 'Patrícia Lopes', 'Florianópolis, SC', '2025-11-22', 11, 38, NULL, 21, 8, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'default_dive.jpg'),
(118, NULL, 'André Carvalho', 'Ilhabela, SP', '2026-01-31', 19, 44, 'Naufrágio Aymoré coberto de corais.', 23, 12, 'Air', NULL, NULL, NULL, 'Rita Souza', NULL, NULL, NULL, 'dive_2.jpg'),
(119, NULL, 'Mariana Pires', 'Bonaire, Caribe', '2026-08-09', 18, 60, 'Mergulho de praia, cavalos-marinhos e tartarugas.', 28, 30, 'Air', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'dive_9.jpg'),
(120, NULL, 'Rodrigo Mendes', 'Arraial do Cabo, RJ', '2026-09-20', 17, 47, 'Gruta Azul com cardume de sardinhas.', 20, 14, 'Air', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'dive_1.jpg'),
(1, 1, NULL, 'Porto da Barra, Salvador, BA', '2025-04-12', 9.5, 45, 'Primeiro mergulho depois da certificação. Muitos sargentinhos.', 26, 8, 'Air', NULL, NULL, NULL, 'Bruno Lima', NULL, NULL, 'Calm', 'dive_2.jpg'),
(2, 1, NULL, 'Praia do Forte, BA', '2025-06-21', 12.0, 50, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'dive_3.jpg'),
(3, 1, NULL, 'Arraial do Cabo, RJ', '2025-08-09', 18.0, 42, 'Água gelada! Vi um cavalo-marinho escondido nas algas.', 17, 12, 'Air', 12, 200, 80, 'Instrutor Paulo', 'Roupa 7 mm, capuz e luvas', 8, 'Moderate', 'dive_4.jpg'),
(4, 1, NULL, 'Fernando de Noronha, PE', '2025-10-30', 24.0, 38, 'Naufrágio da Corveta Ipiranga.', 27, 30, 'Nitrox 32', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'dive_8.jpg'),
(5, 1, NULL, 'Fernando de Noronha, PE', '2025-10-31', 16.0, 55, NULL, 27, 25, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'dive_1.jpg'),
(6, 1, NULL, 'Barra Grande, Maraú, BA', '2026-02-14', 11.0, 33, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'default_dive.jpg'),
(7, 1, NULL, 'Abrolhos, BA', '2026-07-19', 21.5, 47, 'Mergulho noturno. Polvo caçando no recife e bioluminescência na subida.', 24, 12, 'Air', 15, 200, 50, 'Bruno Lima', 'Roupa 5 mm, lanterna principal e reserva', 6, 'Calm', 'dive_9.jpg'),
(8, 2, NULL, 'Porto da Barra, Salvador, BA', '2025-04-12', 10.0, 44, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Ana Costa', NULL, NULL, NULL, 'dive_2.jpg'),
(9, 2, NULL, 'Bonito, MS', '2025-07-05', 8.0, 30, 'Rio da Prata. Não é fundo, mas a visibilidade é incrível.', 22, 45, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'dive_3.jpg'),
(10, 2, NULL, 'Ilhabela, SP', '2025-09-13', 26.0, 36, 'Naufrágio do Príncipe de Astúrias. Fundo e escuro.', 19, 7, 'Nitrox 32', 12, 210, 60, NULL, 'Roupa 7 mm, lanterna', 9, 'Rough', 'dive_8.jpg'),
(11, 2, NULL, 'Maragogi, AL', '2026-01-08', 14.0, 60, NULL, 28, NULL, 'Air', NULL, NULL, NULL, NULL, NULL, NULL, 'Calm', 'dive_5.jpg'),
(12, 2, NULL, 'Abrolhos, BA', '2026-07-19', 35.0, 25, 'Mergulho mais fundo até agora. Tempo de fundo curto para ficar dentro do limite sem descompressão.', 23, 15, 'Air', NULL, NULL, NULL, 'Ana Costa', NULL, NULL, 'Moderate', 'default_dive.jpg');
