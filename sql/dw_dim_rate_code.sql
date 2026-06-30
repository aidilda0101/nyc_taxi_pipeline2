CREATE TABLE IF NOT EXISTS dw.dim_rate_code (
    rate_code_key SMALLINT PRIMARY KEY,
    rate_code_desc TEXT
);

INSERT INTO dw.dim_rate_code VALUES
(1, 'Standard rate'),
(2, 'JFK'),
(3, 'Newark'),
(4, 'Nassau or Westchester'),
(5, 'Negotiated fare'),
(6, 'Group ride'),
(-1, 'Unknown');

