CREATE TABLE clientes (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre     VARCHAR(120) NOT NULL,
    correo     VARCHAR(150) NOT NULL UNIQUE,
    telefono   VARCHAR(20),
    activo     BOOLEAN      NOT NULL DEFAULT TRUE,
    creado_en  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE direcciones (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cliente_id  BIGINT       NOT NULL REFERENCES clientes (id) ON DELETE CASCADE,
    calle       VARCHAR(200) NOT NULL,
    ciudad      VARCHAR(100) NOT NULL,
    provincia   VARCHAR(100) NOT NULL,
    principal   BOOLEAN      NOT NULL DEFAULT FALSE
);

-- PostgreSQL no indexa las claves foráneas automáticamente.
CREATE INDEX idx_direcciones_cliente_id ON direcciones (cliente_id);
