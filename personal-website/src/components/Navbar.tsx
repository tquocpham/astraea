import { useAppDispatch, useAppSelector } from '../hooks'
import { setActivePage } from '../store/navSlice'

const pages = ['home', 'about', 'projects', 'contact'] as const

export default function Navbar() {
  const dispatch = useAppDispatch()
  const activePage = useAppSelector((state) => state.nav.activePage)

  return (
    <nav className="flex gap-6 px-8 py-4 border-b border-gray-200 bg-white shadow-sm">
      {pages.map((page) => (
        <button
          key={page}
          onClick={() => dispatch(setActivePage(page))}
          className={`capitalize text-sm font-medium transition-colors ${
            activePage === page
              ? 'text-blue-600 border-b-2 border-blue-600'
              : 'text-gray-500 hover:text-gray-900'
          }`}
        >
          {page}
        </button>
      ))}
    </nav>
  )
}
