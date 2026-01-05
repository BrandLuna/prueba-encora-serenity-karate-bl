@parabank @smoke
Feature: Parabank API - Tests Individuales de Gestión de Cuentas

  Background:
    * url 'https://parabank.parasoft.com/parabank/services/bank'
    * def credentials = read('file:../test-data/credentials.json')

    # Autenticar para obtener el customerId
    Given path 'login', credentials.username, credentials.password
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


  @test1
  Scenario: Test 1 - Crear Nueva Cuenta de Ahorros
    Given path 'createAccount'
    And param customerId = customerId
    And param newAccountType = 1
    And param fromAccountId = cuentaCorrienteId
    And header Accept = 'application/json'
    When method post
    Then status 200
    And match response.id == '#number'
    And match response.type == 'SAVINGS'
    And match response.balance == '#number'
    And assert response.balance >= 0
    * def cuentaAhorrosId = response.id


  @test2
  Scenario: Test 2 - Obtener ID de la cuenta del cliente
    * def resultadoTest1 = callonce read('classpath:tests/features/parabank-tests.feature@test1')
    * def cuentaAhorrosId = resultadoTest1.cuentaAhorrosId

    Given path 'accounts', cuentaAhorrosId
    And header Accept = 'application/json'
    When method get
    Then status 200
    And match response.id == cuentaAhorrosId
    And match response.type == 'SAVINGS'
    And match response.customerId == customerId
    And match response.balance == '#number'
    And assert response.balance >= 0


  @test3
  Scenario: Test 3 - Transferir Fondos
    * def resultadoTest1 = callonce read('classpath:tests/features/parabank-tests.feature@test1')
    * def cuentaAhorrosId = resultadoTest1.cuentaAhorrosId

    Given path 'transfer'
    And param fromAccountId = cuentaCorrienteId
    And param toAccountId = cuentaAhorrosId
    And param amount = 50
    And header Accept = 'application/json'
    When method post
    Then status 200
    And match response contains 'Successfully transferred $50'


  @test4
  Scenario Outline: Test 4 - Validar Transacciones en <tipoCuenta>
    * def resultadoTest3 = callonce read('classpath:tests/features/parabank-tests.feature@test3')
    * def cuentaAhorrosId = resultadoTest3.resultadoTest1.cuentaAhorrosId
    * def cuentaId = <cuentaId>

    Given path 'accounts', cuentaId, 'transactions'
    And header Accept = 'application/json'
    When method get
    Then status 200
    And match response == '#array'

    # Buscar transacción de $50 del tipo esperado
    * def txFiltradas = karate.filter(response, x => x.amount == 50 && x.type == '<tipoTransaccion>')
    # Validar que existe la transacción
    * assert txFiltradas.length > 0
    # Validar la transacción encontrada
    * def tx = txFiltradas[0]
    * match tx.accountId == cuentaId
    # Validar que el monto coincida
    * match tx.amount == 50
    # Validar tipo de transacción correcto
    * match tx.type == '<tipoTransaccion>'
    # Validar timestamp presente
    * match tx.date == '#number'
    * assert tx.date > 0
    * match tx.description == '<descripcionEsperada>'

    Examples:
      | tipoCuenta | cuentaId           | tipoTransaccion | descripcionEsperada      |
      | Ahorros    | cuentaAhorrosId    | Credit          | Funds Transfer Received  |
      | Corriente  | cuentaCorrienteId  | Debit           | Funds Transfer Sent      |

