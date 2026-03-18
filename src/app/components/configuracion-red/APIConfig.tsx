export function APIConfig() {
  return (
    <div className="max-w-lg">
      {/* Título de sección */}
      <h2 className="text-xs font-semibold text-gray-700 mb-4">
        Servidor de Conexiones API
      </h2>

      {/* Formulario */}
      <div className="space-y-4">
        {/* Host */}
        <div>
          <label className="block text-xs text-gray-600 mb-1.5">
            Host
          </label>
          <input
            type="text"
            placeholder="192.168.1.100"
            className="w-full h-9 px-3 text-xs border border-gray-300 rounded focus:outline-none focus:border-blue-500"
          />
        </div>

        {/* Token */}
        <div>
          <label className="block text-xs text-gray-600 mb-1.5">
            Token
          </label>
          <input
            type="text"
            placeholder=""
            className="w-full h-9 px-3 text-xs border border-gray-300 rounded focus:outline-none focus:border-blue-500"
          />
        </div>

        {/* Botón Guardar */}
        <div className="pt-4">
          <button className="px-6 py-2 text-xs font-medium text-white bg-blue-600 rounded hover:bg-blue-700 transition-colors">
            GUARDAR
          </button>
        </div>
      </div>
    </div>
  );
}
