import { useAppSelector } from './hooks'
import Navbar from './components/Navbar'
import Home from './pages/home/Home'
import About from './pages/About'
import Projects from './pages/Projects'
import Contact from './pages/Contact'

function App() {
  const activePage = useAppSelector((state) => state.nav.activePage)

  const renderPage = () => {
    switch (activePage) {
      case 'home': return <Home />
      case 'about': return <About />
      case 'projects': return <Projects />
      case 'contact': return <Contact />
    }
  }

  return (
    <div className="min-h-screen bg-gray-50">
      <Navbar />
      <main className="max-w-4xl mx-auto px-8 py-12">
        {renderPage()}
      </main>
    </div>
  )
}

export default App
