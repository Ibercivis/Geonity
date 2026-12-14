import {createRoot} from 'react-dom/client'
import {TooltipProvider} from '../src/components/ui/tooltip'
import {Providers} from './compositions'
import {CatalogApp} from './CatalogApp'
import i18n from 'i18next'
import {initReactI18next} from 'react-i18next'
import es from '../src/locales/es.json'
import './theme.css'
import './catalog.css'
void i18n.use(initReactI18next).init({lng:'es',resources:{es:{translation:es}}})
createRoot(document.getElementById('root')!).render(<Providers><TooltipProvider><CatalogApp/></TooltipProvider></Providers>)
