--liquibase formatted sql

--changeset nazri:004-seed-books
INSERT INTO books (title, author, isbn, total_copies, available_copies) VALUES
('Əli və Nino',  'Qurban Səid',          '9789952000001', 3, 3),
('Dəli Kür',     'İsmayıl Şıxlı',        '9789952000002', 2, 2),
('Ölülər',       'Cəlil Məmmədquluzadə', '9789952000003', 1, 1),
('Clean Code',   'Robert C. Martin',     '9780132350884', 2, 2);

--changeset nazri:005-seed-members
INSERT INTO members (full_name, email) VALUES
('Nazrin Abbasova', 'nazrin@example.com'),
('Murad Əliyev',    'murad@example.com'),
('Leyla Həsənova',  'leyla@example.com');
