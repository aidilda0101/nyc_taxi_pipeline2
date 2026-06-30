CREATE TABLE IF NOT EXISTS dw.dim_payment_type (
    payment_type_key SMALLINT PRIMARY KEY,
    payment_type_desc TEXT
);

INSERT INTO dw.dim_payment_type VALUES
(1, 'Credit card'),
(2, 'Cash'),
(3, 'No charge'),
(4, 'Dispute'),
(5, 'Unknown'),
(6, 'Voided trip'),
(-1, 'Unknown');

