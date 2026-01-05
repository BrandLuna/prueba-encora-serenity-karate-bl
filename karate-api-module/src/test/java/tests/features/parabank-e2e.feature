@parabank @e2e
Feature: Parabank API - Flujo End to End de Gestión de Cuentas

  Background:
    * url 'https://parabank.parasoft.com/parabank/services/bank'

    # Autenticar para obtener el customerId
    Given path 'login', 'User_Test01', '12345'
    And header Accept = 'application/json'
    When method get
    Then status 200
    * def customerId = response.id

    # Obtener cuenta corriente por defecto
    Given path 'customers', customerId, 'accounts'
    And header Accept = 'application/json'
    When method get
    Then status 200
    * def cuentaCorrienteId = karate.filter(response, x => x.type == 'CHECKING')[0].id


  @flujo-completo
  Scenario: Flujo Completo - Crear Cuenta, Verificar, Transferir y Validar Transacciones
    # PASO 1: Crear cuenta de ahorros
    Given path 'createAccount'
    And param customerId = customerId
    And param newAccountType = 1
    And param fromAccountId = cuentaCorrienteId
    And header Accept = 'application/json'
    When method post
    Then status 200
    * def cuentaAhorrosId = response.id

    # PASO 2: Verificar asociación
    Given path 'accounts', cuentaAhorrosId
    And header Accept = 'application/json'
    When method get
    Then status 200
    And match response.type == 'SAVINGS'
    And match response.balance == '#number'

    # PASO 3: Transferir fondos
    Given path 'transfer'
    And param fromAccountId = cuentaCorrienteId
    And param toAccountId = cuentaAhorrosId
    And param amount = 100
    And header Accept = 'application/json'
    When method post
    Then status 200

    # PASO 4: Validar transacciones
    Given path 'accounts', cuentaAhorrosId, 'transactions'
    And header Accept = 'application/json'
    When method get
    Then status 200
    And match response == '#array'
    # Buscar transacción de $100 tipo Credit
    * def txFiltradas = karate.filter(response, x => x.type == 'Credit' && x.amount == 100)
    # Validar que existe la transacción
    * assert txFiltradas.length > 0
    # Validar la transacción encontrada
    * def tx = txFiltradas[0]
    * match tx.accountId == cuentaAhorrosId
    # Validar que el monto coincida
    * match tx.amount == 100
    # Validar tipo de transacción correcto
    * match tx.type == 'Credit'
    # Validar timestamp presente
    * match tx.date == '#number'
    * assert tx.date > 0
    * match tx.description == 'Funds Transfer Received'

