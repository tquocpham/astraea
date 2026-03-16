import { createSlice, PayloadAction } from '@reduxjs/toolkit'

type Page = 'home' | 'about' | 'projects' | 'contact'

interface NavState {
  activePage: Page
}

const initialState: NavState = {
  activePage: 'home',
}

const navSlice = createSlice({
  name: 'nav',
  initialState,
  reducers: {
    setActivePage: (state, action: PayloadAction<Page>) => {
      state.activePage = action.payload
    },
  },
})

export const { setActivePage } = navSlice.actions
export default navSlice.reducer
