import { useState } from 'react';
import { ChevronDown, ChevronRight, MoreVertical } from 'lucide-react';
import { Checkbox } from './ui/checkbox';

interface ConnectionData {
  id: string;
  ip: string;
  codPlan: string;
  plan: string;
  precioPlan: string;
  nodo: string;
  fechaInicio: string;
  ultimaMod: string;
  direccion: string;
  usuario: string;
  password: string;
  mac: string;
  ciudad: string;
  numeroSerie: string;
}

const sampleData: ConnectionData = {
  id: '12348',
  ip: '10.7.4.25',
  codPlan: '10DHOGAP',
  plan: '100 MEGAS TU FIBRA...',
  precioPlan: '30.000,00',
  nodo: 'HUAWEI1',
  fechaInicio: '27/02/2024',
  ultimaMod: '18/11/2024',
  direccion: 'CAUCETE - BARRIO CO...',
  usuario: '',
  password: '',
  mac: 'C0:25:67:92:5D:64',
  ciudad: 'Caucete',
  numeroSerie: '',
};

export function ConnectionsTable() {
  const [expanded, setExpanded] = useState(false);
  const [recordsPerPage, setRecordsPerPage] = useState('10');

  return (
    <div className="flex-1 flex flex-col bg-gray-50">
      {/* Table Container */}
      <div className="flex-1 overflow-auto">
        <table className="w-full text-xs">
          <thead className="bg-gray-100 sticky top-0 z-10">
            <tr className="border-b border-gray-200">
              <th className="px-3 py-2 text-left w-10">
                <Checkbox />
              </th>
              <th className="px-3 py-2 text-left w-10"></th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">Id</th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">Ip</th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">Cod. Plan</th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">Plan</th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">Precio plan</th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">Nodo</th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">Fecha de inicio</th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">Última mod.</th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">Dirección</th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">Usuario</th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">Contraseña</th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">MAC</th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">Ciudad</th>
              <th className="px-3 py-2 text-left font-medium text-gray-700">Número de serie</th>
              <th className="px-3 py-2 text-center w-10">
                <MoreVertical className="w-4 h-4 mx-auto" />
              </th>
            </tr>
          </thead>
          <tbody className="bg-white">
            <tr className="border-b border-gray-200 hover:bg-gray-50">
              <td className="px-3 py-2">
                <Checkbox />
              </td>
              <td className="px-3 py-2">
                <button 
                  onClick={() => setExpanded(!expanded)}
                  className="hover:bg-gray-100 rounded p-0.5"
                >
                  {expanded ? (
                    <ChevronDown className="w-4 h-4 text-gray-600" />
                  ) : (
                    <ChevronRight className="w-4 h-4 text-gray-600" />
                  )}
                </button>
              </td>
              <td className="px-3 py-2 text-gray-700">{sampleData.id}</td>
              <td className="px-3 py-2">
                <span className="px-2 py-0.5 bg-blue-100 text-blue-700 rounded text-xs">
                  {sampleData.ip}
                </span>
              </td>
              <td className="px-3 py-2 text-gray-700">{sampleData.codPlan}</td>
              <td className="px-3 py-2 text-gray-700">{sampleData.plan}</td>
              <td className="px-3 py-2 text-gray-700">{sampleData.precioPlan}</td>
              <td className="px-3 py-2 text-gray-700">{sampleData.nodo}</td>
              <td className="px-3 py-2 text-gray-700">{sampleData.fechaInicio}</td>
              <td className="px-3 py-2 text-gray-700">{sampleData.ultimaMod}</td>
              <td className="px-3 py-2 text-gray-700">{sampleData.direccion}</td>
              <td className="px-3 py-2 text-gray-700">{sampleData.usuario}</td>
              <td className="px-3 py-2 text-gray-700">{sampleData.password}</td>
              <td className="px-3 py-2">
                <a href="#" className="text-blue-600 hover:underline">
                  {sampleData.mac}
                </a>
              </td>
              <td className="px-3 py-2 text-gray-700">{sampleData.ciudad}</td>
              <td className="px-3 py-2 text-gray-700">{sampleData.numeroSerie}</td>
              <td className="px-3 py-2 text-center">
                <button className="hover:bg-gray-100 rounded p-1">
                  <MoreVertical className="w-4 h-4 text-gray-600" />
                </button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      {/* Pagination */}
      <div className="bg-white border-t border-gray-200 px-4 py-2 flex items-center justify-between">
        <div className="flex items-center gap-2 text-xs text-gray-600">
          <span>Mostrar</span>
          <select 
            value={recordsPerPage}
            onChange={(e) => setRecordsPerPage(e.target.value)}
            className="border border-gray-300 rounded px-2 py-1 text-xs outline-none"
          >
            <option value="10">10</option>
            <option value="25">25</option>
            <option value="50">50</option>
            <option value="100">100</option>
          </select>
          <span>registros</span>
        </div>

        <div className="flex items-center gap-3 text-xs">
          <button className="px-2 py-1 border border-gray-300 rounded hover:bg-gray-50">
            &lt;
          </button>
          <span className="px-3 py-1 bg-blue-600 text-white rounded">1</span>
          <button className="px-2 py-1 border border-gray-300 rounded hover:bg-gray-50">
            &gt;
          </button>
        </div>

        <div className="text-xs text-gray-600">
          Registros del 1 al 1 de 1 registros
        </div>
      </div>
    </div>
  );
}
