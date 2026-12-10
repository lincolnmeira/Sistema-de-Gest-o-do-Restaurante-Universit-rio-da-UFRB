USE ru_ufrb;

CREATE TABLE IF NOT EXISTS `AUDITORIA_CARTEIRA` (
    `id_auditoria_carteira` BIGINT NOT NULL AUTO_INCREMENT,
    `id_carteira` INT NOT NULL,
    `id_usuario` INT NOT NULL,
    `saldo_armazenado` DECIMAL(12,2) NOT NULL,
    `saldo_calculado` DECIMAL(12,2) NOT NULL,
    `diferenca` DECIMAL(12,2) NOT NULL,
    `data_hora` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `descricao` TEXT NOT NULL,
    PRIMARY KEY (`id_auditoria_carteira`),
    KEY `ix_auditoria_carteira_data` (`id_carteira`, `data_hora`),
    CONSTRAINT `fk_auditoria_carteira_carteira`
        FOREIGN KEY (`id_carteira`) REFERENCES `CARTEIRA` (`id_carteira`),
    CONSTRAINT `fk_auditoria_carteira_usuario`
        FOREIGN KEY (`id_usuario`) REFERENCES `USUARIO` (`id_usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
