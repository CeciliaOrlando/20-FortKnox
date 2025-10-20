🛡️ FortKnox.sol: ¡Mi Bóveda Digital es a Prueba de Hackers!

¡Hola! Este proyecto me hizo entender que en Solidity, la seguridad no es una opción, ¡es una obligación! Construí FortKnox.sol, una simple bóveda de depósitos/retiros, pero con una defensa crítica: está blindada contra el ataque de reentrancy que drenó millones de dólares en el famoso hackeo de The DAO.

Ahora, mi contrato no solo funciona, ¡es seguro! 💪

🤯 Lo que Aprendí: El Fantasma de la Reentrancy
La lección más importante es que las llamadas externas son un riesgo. Si mi contrato llama a otro contrato (como cuando envío Ether a un usuario con msg.sender.call{value: amount}("")), ese contrato externo puede llamarme de vuelta antes de que termine mi ejecución.

🔪 El Ataque Explicado
En un contrato vulnerable:

Verificación OK: El atacante llama a withdraw(10 ETH). El contrato verifica: require(balances[attacker] >= 10 ETH); (Pasa).

Llamada Externa (Vulnerabilidad): El contrato envía los 10 ETH al atacante.

El Ataque: El código del atacante, al recibir el Ether, ejecuta su función de fallback y vuelve a llamar a withdraw(10 ETH).

Repetición: Como el saldo del atacante en mi bóveda aún no se ha actualizado, el paso 1 vuelve a pasar... ¡y el atacante drena el contrato repetidamente! 😵‍💫

🛑 La Triple Defensa del Vault
Para convertir mi bóveda en "Fort Knox", apliqué tres capas de seguridad esenciales:

1. El Patrón Checks-Effects-Interactions (CEI)
Esta es la regla de oro de la seguridad en Solidity. Consiste en actualizar el estado interno (Effects) antes de realizar la llamada externa (Interactions).

Mal: Pago → Actualizo saldo. (Permite el ataque).

Bien: Actualizo saldo (balances[msg.sender] -= amount;) → Luego pago.

Al reducir el saldo antes de la llamada, si el atacante reingresa, el chequeo inicial (require(balances[msg.sender] >= amount, ...)) fallará inmediatamente.

2. El Modificador nonReentrant 🔒
Implementado gracias a la librería OpenZeppelin's ReentrancyGuard, este modificador es un candado de seguridad extra, un estándar de la industria.

Cómo Funciona: Al inicio de withdraw, el modificador pone un flag (un candado virtual). Si la función se llama de nuevo antes de que el flag se quite (al finalizar la primera ejecución), revierte la segunda llamada. Es una protección a nivel de mutex o exclusión mutua.

3. Uso de call en Lugar de transfer
Aprendí que para enviar Ether, debo evitar las funciones antiguas como transfer() o send().

Razón: transfer() limita el gas disponible para la función receptora a solo 2300 gas, lo que impide cualquier lógica avanzada o llamadas a contratos en el receptor (aunque esto no previene totalmente el ataque de reentrancy, sí dificulta ciertos patrones de ataque y es la práctica moderna). Usar .call{value: amount}("") junto con el chequeo require(success, ...) es la forma moderna y flexible.

🛠️ Conclusión
Mi contrato FortKnox.sol demuestra que sé cómo gestionar las llamadas externas de forma segura. Es un recordatorio constante de que, cuando un smart contract interactúa con el código de otro desarrollador, ¡debes asumir que el código externo es malicioso hasta que se demuestre lo contrario!

Proyecto desarrollado con una mentalidad de seguridad primero. 🧠